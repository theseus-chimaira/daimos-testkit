"use strict";

// Standalone diagnostic exploration. Until historical startup and exit
// contracts are qualified, no guest outcome constitutes a PASS.
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const { spawnSync } = require("node:child_process");
const [rootArg, selection, stepsArg, secondsArg, worker] = process.argv.slice(2);
const root = path.resolve(rootArg);
const steps = Number(stepsArg), seconds = Number(secondsArg);
if (!Number.isSafeInteger(steps) || steps < 1 ||
    !Number.isSafeInteger(seconds) || seconds < 1 || seconds > 3600)
    throw new Error("Invalid diagnostic limits");
const reference = process.env.PDP10_JS_REFERENCE;
const directory = path.join(root, "diags");
const names = fs.readdirSync(directory).filter(n => /^DBK[A-Z]+\.js$/.test(n))
    .map(n => n.slice(0, -3)).sort();
const selected = selection === "all" ? names : [selection];
if (!selected.length || selected.some(n => !names.includes(n)))
    throw new Error("Unknown diagnostic: " + selection);

if (!worker) {
    // Separate processes enforce wall limits even inside a stuck instruction
    // and release the entire guest memory before the next diagnostic.
    for (const name of selected) {
        const result = spawnSync(process.execPath,
            [__filename, root, name, String(steps), String(seconds), "worker"],
            { timeout: seconds * 1000, killSignal: "SIGKILL", encoding: "utf8", maxBuffer: 1024 * 1024 });
        if (result.stdout) process.stdout.write(result.stdout);
        if (result.stderr) process.stderr.write(result.stderr);
        if (result.status !== 0) console.log(JSON.stringify({ diagnostic: name,
            status: result.error?.code === "ETIMEDOUT" ? "TIMEOUT" : "ERROR",
            detail: result.error?.message || result.signal || result.status }));
    }
    // Exploration must not silently satisfy an acceptance gate.
    process.exitCode = 1;
} else {
    const { createMachine } = require(path.join(root, "node.js"));
    let output = "", count = 0, instruction = null, reason = "step-limit";
    const machine = createMachine({ output: text => {
        if (output.length < 8192) output += text.slice(0, 8192 - output.length);
    }, instructionObserver: {
        cycleStart() {}, cycleEnd() {}, addressStart() {}, addressEnd() {},
        indirect() {}, operand() {}, instruction(cpu, word) { instruction = word; }
    }});
    const { CPU, resetCPU, executeCycle } = machine.context;
    const oct = (n, width) => Number.isSafeInteger(n) ? n.toString(8).padStart(width, "0") : null;
    try {
        resetCPU();
        // Exploratory load order only; not a qualified DEC startup contract.
        for (const name of ["DIAMON", "SUBRTN", selection]) {
            const source = fs.readFileSync(path.join(directory, name + ".js"), "utf8");
            vm.runInNewContext(source, { CPU }, { timeout: 5000 });
        }
        const entry = CPU.PC;
        let referenceResult = null;
        if (reference) {
            // SIMH uses octal monitor deposits. Match the loaded nonzero
            // physical words, explicitly clear all active accumulators.
            const commands = ["reset all"];
            for (let address = 16; address < CPU.memory.length; address++) {
                const word = CPU.memory[address];
                if (word) commands.push("deposit " + oct(address, 1) + " " + oct(word, 12));
            }
            for (let ac = 0; ac < 16; ac++)
                commands.push("deposit " + oct(ac, 1) + " " + oct(CPU.accumulator[ac], 12));
            commands.push("deposit pc " + oct(entry, 6), "step " + steps,
                "examine pc", "examine 0-17", "quit");
            const run = spawnSync(reference, [], { input: commands.join("\n") + "\n",
                encoding: "utf8", timeout: Math.max(100, seconds * 500),
                killSignal: "SIGKILL", maxBuffer: 8 * 1024 * 1024 });
            const transcript = run.stdout || "";
            const pc = transcript.match(/PC:\s*([0-7]+)\s*\n/);
            referenceResult = { status: run.error || run.status !== 0 || !pc ||
                /(?:Invalid argument|Non-existent memory|Unknown command)/i.test(transcript)
                ? "ERROR" : "UNQUALIFIED", pc: pc ? pc[1] : null,
                detail: run.error?.message || null, transcript: transcript.slice(-4096) };
        }
        CPU.halt = 0;
        while (count < steps && !CPU.halt && !CPU.loopPause) {
            count++;
            executeCycle();
        }
        if (CPU.halt) reason = "halt";
        else if (CPU.loopPause) reason = "io-pause";
        console.log(JSON.stringify({ diagnostic: selection, status: "UNQUALIFIED",
            reason, entry: oct(entry, 6), cycles: count, pc: oct(CPU.PC, 6),
            lastPC: oct(CPU.savePC, 6), instruction: oct(instruction, 12),
            flags: oct(CPU.flags, 6), accumulators: CPU.accumulator.map(n => oct(n, 12)),
            reference: referenceResult, output }));
    } catch (error) {
        console.log(JSON.stringify({ diagnostic: selection, status: "UNQUALIFIED",
            reason: "exception", detail: error.message, cycles: count,
            pc: oct(CPU.PC, 6), lastPC: oct(CPU.savePC, 6), instruction: oct(instruction, 12), output }));
    } finally { machine.close(); }
}
