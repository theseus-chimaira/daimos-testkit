"""Inject a test-only poison at the layout-to-preparation boundary."""
from pathlib import Path
import sys
p = Path(sys.argv[1])
s = p.read_text(encoding="ascii")
old = """        for (stage = 0U; stage < 4U && rc == 0; ++stage)
            if (das_overlay_call_v1(&das_stage_loader_v1, stage, &job, &rc) != 0)
                rc = 1;"""
new = """        for (stage = 0U; stage < 4U && rc == 0; ++stage) {
            if (das_overlay_call_v1(&das_stage_loader_v1, stage, &job, &rc) != 0)
                rc = 1;
            if (stage == 0U && rc == 0) {
                unsigned int i;
                kword_t *dead = (kword_t *)&das_layout_output_v2;
                /* Deliberately destroy all former layout state. */
                for (i = 0U; i < sizeof(das_layout_output_v2)/sizeof(kword_t); ++i)
                    dead[i] = 0123456701234UL;
                for (i = DAS_NATIVE_WINDOW_WORDS-DAS_LAYOUT_TAIL_WORDS;
                     i < DAS_NATIVE_WINDOW_WORDS; ++i)
                    das_overlay_window_v1[i] = 0765432107654UL;
            }
        }"""
if s.count(old) != 1:
    raise SystemExit("unexpected native dispatch source")
p.write_text(s.replace(old, new), encoding="ascii")
