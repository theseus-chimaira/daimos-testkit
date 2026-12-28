"use strict";

// Run against the native PDP-10 JS host in the sibling repository.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { spawn } = require("node:child_process");
const { setTimeout: sleep } = require("node:timers/promises");
const root = path.resolve(process.argv[2] || path.join(process.env.HOME, "git/pdp10-js"));
const { createMachine } = require(path.join(root, "node.js"));
const tmp = process.env.TMPDIR || path.join(process.env.HOME, "tmp");
fs.mkdirSync(tmp, { recursive: true });
const dir = fs.mkdtempSync(path.join(tmp, "pdp10-js-node-"));

async function until(predicate) {
    for (let i = 0; i < 500; i++) {
        if (predicate()) return;
        await sleep(10);
    }
    assert.fail("Timed out");
}

async function cliTest() {
    const child = spawn(process.execPath, [path.join(root, "node.js"), "--media-dir", dir]);
    let out = "", err = "";
    child.stdout.on("data", b => { out += b; });
    child.stderr.on("data", b => { err += b; });
    const exited = new Promise(resolve => child.once("exit", resolve));
    try {
        await until(() => out.includes("Boot> "));
        child.stdin.write("help\n");
        await until(() => out.includes("Commands are BOOT, HELP"));
        await until(() => out.split("Boot> ").length >= 4);
        child.stdin.write("boot dpa1\n");
        await until(() => err.includes("dpa1.dsk"));
        await until(() => out.split("Boot> ").length >= 5);
        child.stdin.write("boot dpa0\n");
        await until(() => err.includes("HALT @"));
        assert.match(out, /Press RETURN to continue loading BOOTS/);
        console.log("PASS: native CTY HELP, missing disk recovery, RP03 bootstrap to HALT");
    } finally {
        child.stdin.end();
        child.kill("SIGTERM");
        await exited;
    }
}

// Exercise the shared DMA path, not just the host file writer.
async function persistenceTest() {
    const name = "dpa2.dsk";
    const file = path.join(dir, name);
    const blockSize = 1024 * 1024;
    const position = blockSize - 8;
    const words = [0o123456701234, 0o765432107654];
    fs.writeFileSync(file, Buffer.alloc(blockSize + 8));
    async function transfer(writable, operation, offset) {
        const machine = createMachine({ mediaDir: dir, writable });
        const ctx = machine.context;
        try {
            ctx.CPU.memory[0o100] = 0o37776 * 2 ** 22 + 0o177;
            ctx.CPU.memory[0o101] = 0;
            ctx.CPU.memory[0o200] = operation === 1 ? words[0] : 0;
            ctx.CPU.memory[0o201] = operation === 1 ? words[1] : 0;
            const controller = {
                unit: [{ url: name, cache: [] }],
                cwa: 0o100, cwc: 0, in22Bit: 1,
                postProcess: error => { controller.result = error; }
            };
            ctx.diskIO(operation, controller, 0, offset, 0, 128000, 0);
            await until(() => controller.result !== undefined);
            return { error: controller.result,
                words: [ctx.CPU.memory[0o200], ctx.CPU.memory[0o201]] };
        } finally { machine.close(); }
    }
    assert.equal((await transfer(false, 1, position)).error, 0);
    assert.equal(fs.readFileSync(file).readBigUInt64LE(position), 0n);
    assert.equal((await transfer(true, 1, position)).error, 0);
    assert.deepEqual((await transfer(true, 2, position)).words, words);
    assert.equal((await transfer(true, 1, blockSize + 8)).error, 1);
    assert.equal(fs.statSync(file).size, blockSize + 8);
    for (const method of ["writeSync", "fsyncSync"]) {
        const original = fs[method];
        let injected = false;
        fs[method] = function(fd, ...args) {
            // Do not interfere with session marker writes.
            if (method === "fsyncSync" || args.length === 4) {
                injected = true;
                throw new Error("Injected " + method + " failure");
            }
            return original.call(fs, fd, ...args);
        };
        try {
            assert.equal((await transfer(true, 1, position)).error, 1);
            assert.equal(injected, true);
        } finally { fs[method] = original; }
    }
    createMachine({ mediaDir: dir, writable: true }).close();
    console.log("PASS: volatile writes, cross-block persistence, restart read, bounds and injected I/O errors");
}

// Force a real internal bounds panic after a durable write, at an
// asynchronous host callback boundary. The machine must not resume.
async function panicTest() {
    const name = "dpa0.dsk";
    const file = path.join(dir, name);
    const original = fs.readFileSync(file);
    const data = Buffer.from([1, 2, 3, 4, 5, 0, 0, 0]);
    const errors = [];
    const machine = createMachine({ mediaDir: dir, writable: true,
        onPanic: error => errors.push(error) });
    const ctx = machine.context;
    try {
        ctx.CPU.memory[0o100] = 0o37777 * 2 ** 22 + 0o177;
        ctx.CPU.memory[0o101] = 0;
        ctx.CPU.memory[0o200] = Number(data.readBigUInt64LE());
        const controller = {
            unit: [{ url: name, cache: [] }],
            cwa: 0o100, cwc: 0, in22Bit: 1,
            postProcess: error => { controller.result = error; }
        };
        ctx.diskIO(1, controller, 0, 0, 0, 128000, 0);
        await until(() => controller.result !== undefined);
        assert.equal(controller.result, 0);
        let continued = false;
        ctx.diskBlockReader(name, 0, () => {
            ctx.readWordByPhysical(-1);
            continued = true;
        });
        await until(() => errors.length === 1);
        assert.match(errors[0].message, /PDP10-JS panic at PC/);
        assert.equal(continued, false);
        assert.equal(ctx.CPU.halt, 2);
        assert.equal(ctx.reboot(), false);
        controller.result = undefined;
        ctx.diskIO(1, controller, 0, 0, 0, 128000, 0);
        assert.equal(controller.result, undefined);
        assert.throws(() => ctx.panic(), error => error === errors[0]);
        assert.equal(errors.length, 1);
        machine.start();
        const pc = ctx.CPU.PC;
        await sleep(30);
        assert.equal(ctx.CPU.PC, pc);
        assert.deepEqual(fs.readFileSync(file).subarray(0, data.length), data);
        // No stale writable session remains.
        createMachine({ mediaDir: dir, writable: true }).close();
    } finally {
        machine.close();
        fs.writeFileSync(file, original);
    }
    console.log("PASS: terminal panic, durable writes, lock release and no restart");
}

// Exercise the classic scripts with a mocked browser transport. The CGI
// itself is tested separately; never touch real writable browser media.
function browserPanicTest() {
    const vm = require("node:vm");
    for (const failRelease of [false, true]) {
        const requests = [], alerts = [], timers = [];
        let button, clockStopped = false, navigated = false;
        let releaseFails = failRelease;
        const sandbox = vm.createContext({
            URLSearchParams, crypto: require("node:crypto").webcrypto,
            console: { log() {}, error() {} },
            location: { search: "?writable", pathname: "/ki10/pdp10.html",
                replace() { navigated = true; } },
            document: { createElement: () => ({}),
                body: { insertBefore(element) { button = element; } } },
            alert: message => alerts.push(message),
            setInterval: () => 1,
            clearInterval: id => { assert.equal(id, 1); clockStopped = true; },
            setTimeout: fn => timers.push(fn),
            XMLHttpRequest: class {
                open(method, url, async) {
                    assert.equal(async, false);
                    this.query = url.split("?")[1];
                }
                setRequestHeader() {}
                send() {
                    requests.push(this.query);
                    this.status = this.query === "release" && releaseFails ? 500 : 200;
                }
            }
        });
        for (const script of ["fpp10.js", "pdp10.js", "io.js", "boot.js", "browser-storage.js"])
            vm.runInContext(fs.readFileSync(path.join(root, script), "utf8"), sandbox);
        sandbox.startBrowserEmulator();
        assert.equal(sandbox.diskBlockWriter("dpa0.dsk", 0, Buffer.alloc(8)), true);
        const writer = sandbox.diskBlockWriter;
        assert.throws(() => sandbox.readWordByPhysical(-1), /PDP10-JS panic/);
        assert.equal(clockStopped, true);
        assert.equal(sandbox.CPU.halt, 2);
        assert.equal(sandbox.reboot(), false);
        assert.equal(writer("dpa0.dsk", 0, Buffer.alloc(8)), false);
        for (const timer of timers) timer();
        assert.deepEqual(requests, ["acquire", "0:0", "release"]);
        assert.equal(navigated, false);
        if (failRelease) {
            assert.match(alerts[0], /release failed/);
            releaseFails = false;
            button.onclick();
            assert.equal(navigated, true);
            assert.equal(requests.at(-1), "release");
        } else {
            assert.equal(button.disabled, true);
            assert.match(alerts[0], /Reload the page/);
        }
    }
    console.log("PASS: browser panic release, failed release retry and no restart");
}

async function main() {
    // A synthetic SIMH RP03 image with a HALT at the boot sector.
    const image = Buffer.alloc(5 * 128 * 8);
    image.writeBigUInt64LE(0o254200777000n, 4 * 128 * 8);
    fs.writeFileSync(path.join(dir, "dpa0.dsk"), image);
    let printed = "", errors = 0;
    const machine = createMachine({ mediaDir: dir, printer: s => { printed += s; },
        reportError: () => { errors++; } });
    const ctx = machine.context;
    try {
        const read = (name, block) => new Promise(resolve => ctx.diskBlockReader(name, block, resolve));
        const result = await read("dpa0.dsk", 0);
        assert.equal(result.status, 206);
        assert.equal(result.response.length, image.length);
        assert.deepEqual(result.response, image);
        const cache = [];
        assert.equal(ctx.extractXHR(result, cache, 0), 0);
        assert.equal(cache[0].length, 1024 * 1024);
        assert.equal(cache[0][image.length], 0);
        assert.equal((await read("dpa0.dsk", 1)).status, 416);
        assert.equal((await read("missing.dsk", 0)).status, 500);
        assert.equal(errors, 1);
        ctx.CPU.memory[0o100] = 65 * 2 ** 29 + 66 * 2 ** 22;
        ctx.ioLPT(3, 0o100);
        assert.equal(printed, "AB");
        ctx.ioAPR(3, 0o100);
        assert.equal(ctx.panel.dataSwitches, ctx.CPU.memory[0o100]);
        console.log("PASS: bounded block reads, EOF, error, cache padding, printer, panel");
    } finally {
        machine.close();
    }
    const rebootMachine = createMachine({ mediaDir: dir });
    try {
        const ctx = rebootMachine.context;
        ctx.CPU.halt = 1;
        ctx.CPU.PC = 123;
        ctx.CPU.loopPause = 1;
        assert.equal(ctx.reboot(), false);
        assert.equal(ctx.CPU.PC, 123);
        ctx.CPU.loopPause = 0;
        ctx.RP03.coniStatus |= 16;
        assert.equal(ctx.reboot(), false);
        ctx.RP03.coniStatus &= ~16;
        assert.equal(ctx.reboot(), true);
        assert.equal(ctx.CPU.memory[0o37000], 0o700200200000);
        assert.equal(ctx.reboot(), true);
        console.log("PASS: bootstrap reload and busy reboot rejection");
    } finally { rebootMachine.close(); }
    const alias = path.join(dir, "alias");
    fs.mkdirSync(alias);
    fs.symlinkSync(path.join(dir, "dpa0.dsk"), path.join(alias, "dpa0.dsk"));
    const owner = createMachine({ mediaDir: dir, writable: true });
    try {
        assert.throws(() => createMachine({ mediaDir: dir, writable: true }), /EEXIST/);
        assert.throws(() => createMachine({ mediaDir: alias, writable: true }), /EEXIST/);
    } finally { owner.close(); }
    createMachine({ mediaDir: alias, writable: true }).close();
    fs.linkSync(path.join(dir, "dpa0.dsk"), path.join(alias, "dpa1.dsk"));
    assert.throws(() => createMachine({ mediaDir: dir, writable: true }), /hard links/);
    fs.unlinkSync(path.join(alias, "dpa1.dsk"));
    createMachine({ mediaDir: dir, writable: true }).close();
    console.log("PASS: exclusive writer, symlink alias, hard link rejection, lock release");
    await persistenceTest();
    await panicTest();
    browserPanicTest();
    await cliTest();
}

main().catch(error => { console.error(error); process.exitCode = 1; })
    .finally(() => fs.rmSync(dir, { recursive: true, force: true }));
