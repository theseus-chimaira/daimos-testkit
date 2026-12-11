#!/usr/bin/env python3
"""Boot a 48-KW TSFS image on real AAP bus geometry, with CTY PTY.

Inspect INIT's process descriptor and MM owner table without guest code.
Keep every monitor/CTY observation. No writes to live guest memory.
"""
import json
import os
from pathlib import Path
import pty
import re
import select
import subprocess
import sys
import time
import tty

build, repo, converter, work = map(lambda s: Path(s).resolve(), sys.argv[1:5])
stepped_v17 = "--step-v17" in sys.argv[5:]
work.mkdir(parents=True, exist_ok=True)
emu = work / "emu"
emu.mkdir(exist_ok=True)
art = work / "art"
if not art.exists():
    art.symlink_to(repo / "art")
config = (repo / "emu/init-full-8dt-v1.ini").read_text(encoding="ascii")
config = config.replace("mkdev mem0 moby mem_0",
    "\n".join(f"mkdev mem{i} cmem161C mem_{i}" for i in range(3)))
config = config.replace("connectmem mem0 0 apr 0",
    "\n".join(f"connectmem mem{i} 0 apr {i}" for i in range(3)))
assert "connectmem mem2 0 apr 2" in config and "moby" not in config
for i in range(3):
    media = work / f"dx{i+1}.dtr"
    subprocess.run([str(converter), str(build / f"media/tsfs-root{i}.dta"),
        str(media)], check=True)
    config += f"\nmount dx{i+1} {media}"
# All eight transports exist; blank media for the remaining units.
blank = work / "blank.dta"
with blank.open("wb") as f:
    f.truncate(591872)
subprocess.run([str(converter), str(blank), str(work / "blank.dtr")], check=True)
import shutil
for i in range(4,9):
    media = work / f"dx{i}.dtr"
    if i == 4:
        subprocess.run([str(converter), str(build / "media/dtc3-home-v22.tap"),
            str(media)], check=True)
    else:
        shutil.copyfile(work / "blank.dtr", media)
    config += f"\nmount dx{i} {media}"
(emu / "init.ini").write_text(config + "\n", encoding="ascii")
master, slave = pty.openpty()
tty.setraw(slave)
log = (work / "cty.log").open("wb", buffering=0)
mon = (work / "monitor.log").open("wb", buffering=0)
env = dict(os.environ, SDL_VIDEODRIVER="dummy", SDL_AUDIODRIVER="dummy")
# The AAP monitor prints examine results without fflush. A pipe is
# normally block buffered; select() cannot see those buffered words.
# Select unbuffered stdout for the monitor protocol.
proc = subprocess.Popen(["stdbuf", "-o0", "-e0", str(repo / "emu/pdp6")], cwd=emu,
    env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT, bufsize=0)
seen = bytearray()
monitor = bytearray()
phase_timeout = int(os.environ.get("AAP_TIMEOUT_V13","900"))
monitor_timeout = int(os.environ.get("AAP_MONITOR_TIMEOUT_V13","120"))
symbols = {}
for line in (build / "kcore.map").read_text().splitlines():
    m = re.fullmatch(r"(\S+)\s+([0-7]+)", line.strip())
    if m:
        symbols[m[1]] = int(m[2],8)

def pump(seconds):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        if proc.poll() is not None:
            raise RuntimeError(f"AAP exited {proc.returncode}")
        ready, _, _ = select.select([master,proc.stdout],[],[],
            min(0.1,max(0,end-time.monotonic())))
        for fd in ready:
            data = os.read(master if fd == master else proc.stdout.fileno(),8192)
            if fd == master:
                log.write(data)
                seen.extend(data)
            else:
                mon.write(data)
                monitor.extend(data)

def command(s):
    proc.stdin.write((s+"\n").encode("ascii"))
    proc.stdin.flush()

def wait_for(pattern,start=0,limit=None):
    end = time.monotonic() + (limit if limit is not None else phase_timeout)
    while time.monotonic()<end:
        m = re.search(pattern,seen[start:])
        if m:
            return start+m.end()
        if b"?RT" in seen or b"SWAP                              FAIL" in seen:
            raise RuntimeError("root/PURE boot failure")
        pump(0.2)
    raise RuntimeError(f"timeout waiting for {pattern!r}, CTY={bytes(seen[-600:])!r}")

def send(data):
    for ch in data:
        os.write(master,bytes([ch]))
        pump(0.25)

def readwords(base,count=1):
    mark=len(monitor)
    command(f"examine {base:06o}-{base+count-1:06o}")
    end=time.monotonic()+monitor_timeout
    while time.monotonic()<end:
        pump(0.1)
        vals={int(a,8):int(v,8) for a,v in
            re.findall(rb"(?m)^(?:> )*([0-7]{6}): ([0-7]{12})\r?$", monitor[mark:])}
        if all(a in vals for a in range(base,base+count)):
            return [vals[a] for a in range(base,base+count)]
    raise RuntimeError(f"monitor examine failed at {base:06o}: {bytes(monitor[mark:][-400:])!r}")

def snapshot(label):
    table=readwords(symbols["proc_table"])[0]
    meta,vm,sched=readwords(table+3,3)
    area=meta>>18
    cred=readwords(area+0o66)[0]
    mapbase,slots=readwords(symbols["proc_storage_runtime_v29"],2)
    mode=(readwords(mapbase)[0]>>2)&3
    count=readwords(symbols["mm_extent_count"])[0]
    if not 0 < count <= 136:
        raise RuntimeError(f"invalid MM extent count {count}")
    # mm_extents is an inline array in KCORE.
    extbase=symbols["mm_extents"]
    ext=readwords(extbase,count*2)
    again=readwords(extbase,count*2)
    if ext != again or readwords(symbols["mm_extent_count"])[0] != count:
        raise RuntimeError("MM table changed during monitor sampling")
    if readwords(table+3,3) != [meta,vm,sched]:
        raise RuntimeError("INIT descriptor changed during monitor sampling")
    owners=[dict(base=span&0o777777,words=span>>18,type=(m>>18)&7)
        for span,m in zip(ext[::2],ext[1::2])
        if m&0o777777==1 and ((m>>18)&7) in (1,4)]
    all_extents = [dict(base=span&0o777777, words=span>>18,
        type=(m>>18)&7, owner=m&0o777777, pins=(m>>21)&255)
        for span,m in zip(ext[::2],ext[1::2])]
    out=dict(label=label,vm_base=vm&0o777777,vm_words=vm>>18,
        state=sched>>33,transition=bool(meta&(1<<16)),
        mode=mode,zero_tail=bool(cred&(1<<31)),owners=owners,
        private_words=sum(x["words"] for x in owners))
    if stepped_v17:
        out["all_extents"] = all_extents
        out["uarea"] = area
        out["backing"] = readwords(area+0o506)[0]
    print(json.dumps(out),flush=True)
    with (work/"snapshots.jsonl").open("a") as f:
        f.write(json.dumps(out)+"\n")
    return out

try:
    pump(0.5)
    for s in [f"mount tty {os.ttyname(slave)}",f"mount ptr {build/'stage1-dtc.pt'}",
            "switches 02","ptrmotor ptr on","power on",
            "deposit 020 0710600000060","deposit 021 0710740000010",
            "deposit 022 0254000000021","deposit 023 0710440000026",
            "deposit 024 0710740000010","deposit 025 0254000000024",
            "deposit 026 000000000000","deposit 027 0254000000021","start 020"]:
        command(s)
        pump(0.08)
    print("AAP: three 16K modules, TSFS mounted, boot started",flush=True)
    wait_for(rb"INIT V1")
    if not re.search(rb"MEM\s+48 K",seen) or not re.search(rb"PURE\s+LOADED",seen):
        raise RuntimeError("48K/PURE banner missing")
    print("PASS 48K TSFS/PURE boot to INIT",flush=True)
    wait_for(rb"LOGIN: ")
    print("PASS LOGIN prompt",flush=True)
    snapshot("login")
    send(b"ROOT")
    wait_for(rb"LOGIN: ROOT",limit=120)
    send(b"\r")
    wait_for(rb"DSH V1")
    wait_for(rb"# ")
    print("PASS LOGIN -> DSH",flush=True)
    snapshot("shell")
    start=len(seen)
    send(b"PRESS\r")
    press_ended = False
    if stepped_v17:
        # Only the existing policy decides whether a DROP is needed.
        # Avoid impossible requests, which trigger requester-only OOM
        # without attempting reclaim. Bound requests by actual MM arenas.
        arena_count = readwords(symbols["mm_arena_count"])[0]
        if not 1 <= arena_count <= 3:
            raise RuntimeError("invalid MM arena count")
        arenas = readwords(symbols["mm_arenas"], arena_count)
        max_words = max(((a&0o777777)+(a>>18)-
            (((a&0o777777)+1023)&~1023))//1024*1024 for a in arenas)
        print("Maximum aligned arena words:", max_words, flush=True)
        pos = start
        held = None
        for step in range(49):
            pos = wait_for(rb"(?m)^(?:P|E)\r?\n|# ", pos)
            event = bytes(seen[:pos]).splitlines()[-1].strip()
            held = snapshot("pressure-step-%02d" % step)
            press_ended = event == b"#"
            if (held["private_words"] == 0 and held["vm_base"] == 0
                    and held["mode"] == 2 and held["zero_tail"]
                    and not held["transition"] and held["state"] == 3):
                print("PASS INIT zero private user extent under actual BRK pressure",flush=True)
                if press_ended:
                    print("PRESS ended after committed DROP; no release input needed",flush=True)
                break
            if press_ended:
                raise RuntimeError("PRESS ended before zero-tail DROP")
            if event != b"P":
                send(b"X\r")
                raise RuntimeError("BRK returned a refusal before zero DROP")
            # At the first marker the shell's foreground child is the
            # sole additional live PROCESS owner (INIT=1, DSH=2).
            extra = [x for x in held["all_extents"]
                if x["type"] == 1 and x["owner"] > 2]
            if len(extra) != 1 or extra[0]["words"]+1024 > max_words:
                send(b"X\r")
                raise RuntimeError("no further feasible PRESS growth")
            send(b"G\r")
        else:
            raise RuntimeError("bounded PRESS loop exhausted")
    else:
        wait_for(rb"(?m)^\^\r?\n",start)
        held = snapshot("pressure")
        if held["private_words"] != 0 or held["mode"] != 2 or not held["zero_tail"] or held["transition"]:
            print("FAIL INIT did not commit a zero-length suffix",flush=True)
        else:
            print("PASS INIT zero private user extent under actual BRK pressure",flush=True)
    if not press_ended:
        start=len(seen)
        send(b"X\r" if stepped_v17 else b"X")
        wait_for(rb"# ",start)
    snapshot("after-pressure")
    start=len(seen)
    send(b"EXIT\r")
    wait_for(rb"LOGIN: ",start)
    resumed = snapshot("respawn")
    print("PASS DSH EXIT -> LOGIN respawn",flush=True)
    if held["private_words"] != 0 or held["mode"] != 2 or not held["zero_tail"] or held["transition"]:
        raise RuntimeError("no zero-tail eviction witness")
    if (resumed["mode"] != 0 or resumed["private_words"] != 2048
            or resumed["zero_tail"] or resumed["transition"]
            or resumed["vm_base"] == 0 or resumed["state"] != 3
            or (stepped_v17 and resumed["uarea"] != held["uarea"])):
        raise RuntimeError("no restored INIT witness")
    print("PASS INIT complete DROP and restore lifecycle",flush=True)
except Exception as exc:
    print(f"FAIL {exc}",flush=True)
    if proc.poll() is None:
        command("cpustatus")
        pump(0.5)
    sys.exit(1)
finally:
    if proc.poll() is None:
        try:
            command("quit")
            proc.wait(timeout=5)
        except (BrokenPipeError,subprocess.TimeoutExpired):
            proc.kill()
            proc.wait()
    os.close(master)
    os.close(slave)
    log.close()
    mon.close()
