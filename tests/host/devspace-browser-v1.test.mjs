// Offline host-side tests. No browser, provider account, or network needed.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile, mkdtemp, writeFile, rm } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { homedir } from 'node:os';
import { pathToFileURL } from 'node:url';
import { spawnSync } from 'node:child_process';

const root = resolve(process.env.DAIMOS_ROOT || join(homedir(), 'git', 'DAIMOS'));
const dir = join(root, '.devspace', 'browser-v1');
const script = join(dir, 'agent.mjs');
const { validName, localUrl, validateAdapter } = await import(pathToFileURL(script));
const example = JSON.parse(await readFile(join(dir, 'local-adapter.example.json'), 'utf8'));

test('only literal loopback HTTP(S) addresses accepted', () => {
    assert.equal(localUrl('http://127.0.0.1:8080/').origin, 'http://127.0.0.1:8080');
    assert.equal(localUrl('http://[::1]:8080/').hostname, '[::1]');
    for (const url of ['https://venice.ai/', 'https://chat.qwen.ai/',
        'http://localhost/', 'http://127.0.0.1.example.org/',
        'http://user:pass@127.0.0.1/', 'file:///etc/passwd']) {
        assert.throws(() => localUrl(url));
    }
});

test('disabled default and explicit zero-cost local opt-in', () => {
    assert.throws(() => validateAdapter(example));
    const enabled = { ...example, enabled: true, zeroCost: true };
    assert.equal(validateAdapter(enabled).hostname, '127.0.0.1');
    for (const override of [{ zeroCost: false }, { complete: '' },
        { timeoutMs: 0 }, { timeoutMs: 300001 }, { name: '../other' },
        { url: 'https://example.org/' }]) {
        assert.throws(() => validateAdapter({ ...enabled, ...override }));
    }
    assert.throws(() => validName('../secret'));
});

test('catalog is manual-only; Venice excluded; manual round trip offline', async () => {
    const catalog = JSON.parse(await readFile(join(dir, 'providers.json'), 'utf8'));
    assert.equal(Object.keys(catalog).length, 15);
    assert.equal(Object.hasOwn(catalog, 'venice'), false);
    for (const provider of Object.values(catalog)) assert.equal(provider.mode, 'manual');
    const tempRoot = process.env.TMPDIR || join(homedir(), 'tmp');
    const { mkdir } = await import('node:fs/promises');
    await mkdir(tempRoot, { recursive: true });
    const tmp = await mkdtemp(join(tempRoot, 'devspace-browser-v1-test-'));
    const run = (...args) => spawnSync(process.execPath, [script, ...args], {
        encoding: 'utf8', env: { ...process.env, XDG_STATE_HOME: tmp }
    });
    try {
        const prompt = join(tmp, 'prompt.txt');
        await writeFile(prompt, 'Offline fixture');
        assert.equal(run('manual-new', 'venice', prompt).status, 1);
        const result = run('manual-new', 'qwen', prompt);
        assert.equal(result.status, 0, result.stderr);
        const job = JSON.parse(result.stdout);
        assert.equal(await readFile(job.prompt, 'utf8'), 'Offline fixture');
        await writeFile(job.reply, 'Fixture reply');
        assert.equal(run('manual-read', job.id).stdout.trim(), 'Fixture reply');
        assert.equal(run('manual-read', '../secret').status, 1);
        assert.equal(run('run-local', join(dir, 'local-adapter.example.json'), prompt).status, 1);
    } finally { await rm(tmp, { recursive: true, force: true }); }
});
