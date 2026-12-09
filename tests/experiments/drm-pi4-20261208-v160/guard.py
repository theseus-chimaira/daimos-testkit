#!/usr/bin/env python3
"""Guard shared PI4 against unowned or polled drum completions."""
from pathlib import Path
import sys
p=Path(sys.argv[1])/'system/kernel/drivers/drm236_io.s'
s=p.read_text();a='drm236_pi_handler:\n        coni    0010,1';assert s.count(a)==1
s=s.replace(a,'''drm236_pi_handler:
        ; PI4 is shared. Only service an armed runtime request; an
        ; unrelated terminal IRQ must not acknowledge polled DMA.
        skipn   drm236_active_request
        jrst    pdp10_pi_dispatch_done
        coni    0400,2
        andi    2,7
        caie    2,DRM_PI_LEVEL
        jrst    pdp10_pi_dispatch_done
        coni    0010,1''');p.write_text(s)
