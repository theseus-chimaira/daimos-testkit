"""Check and compare V9 and prepared-iterator V10 overlay IO and cold dispatch."""
import argparse
from collections import Counter
import importlib.util
from pathlib import Path
import re

base = Path(__file__).resolve().parent.parent / "das-stream-20261206-v1" / "measure-v1.py"
spec = importlib.util.spec_from_file_location("stream_measure", base)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)

def cold_runs(log):
    names = []
    counts = {}
    active = {}
    name = None
    for line in log.read_text().splitlines():
        if line.startswith("# ") and ("DAS -" in line or "/EXEC/DAS -" in line):
            m = re.search(r" -O /WORK/([A-Z0-9]+)\.(DXR|DOBJ)", line)
            if m:
                name = ".".join(m.groups())
        m = re.search(r"DASCOLD slot=(\d+) operation=(\d+)", line)
        if m:
            slot, op = map(int, m.groups())
            assert 0 <= op <= 12
            active.setdefault(slot, Counter())[op] += 1
        m = re.search(r"DASOBS V1 slot=(\d+) ", line)
        if m:
            assert name and name not in counts
            counts[name] = active.pop(int(m[1]), Counter())
    assert not active
    return counts

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for n in ("v9-log", "v9-bundle", "v10-log", "v10-bundle"):
        p.add_argument("--"+n, type=Path, required=True)
    a = p.parse_args()
    old = mod.summarize(a.v9_log, a.v9_bundle)
    new = mod.summarize(a.v10_log, a.v10_bundle)
    co, cn = cold_runs(a.v9_log), cold_runs(a.v10_log)
    assert set(old) == set(new) == set(co) == set(cn)
    print("workload\tversion\tloads\tcold\tseeks\tbackward\tback_words\tread_calls\tread_words\tstack\tpeak\tinsn\toperations")
    for name in old:
        x, y = old[name], new[name]
        # Prepared lists eliminate only the per-value and end checks.
        expected = co[name].copy()
        del expected[1]
        del expected[2]
        assert expected == cn[name]
        assert len(x["loads"]) - len(y["loads"]) == 2*(co[name][1]+co[name][2])
        assert x["loads"].count(4) == sum(co[name].values())
        assert y["loads"].count(4) == sum(cn[name].values())
        assert x["vm"] == y["vm"] == 15360 and x["peak"] == y["peak"] == 15688
        for ver, z, c in (("V9", x, co[name]), ("V10", y, cn[name])):
            values = [name, ver, len(z["loads"]), z["loads"].count(4)]
            values += [z[k] for k in ("seeks", "backward", "back_words", "read_calls",
                                      "read_words", "stack", "peak", "insn")]
            values += [",".join("%d:%d" % v for v in sorted(c.items())) or "-"]
            print("\t".join(map(str, values)))
    print("Completed workloads", len(old), len(new))

if __name__ == "__main__":
    main()
