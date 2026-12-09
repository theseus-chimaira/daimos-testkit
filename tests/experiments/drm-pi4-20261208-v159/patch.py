#!/usr/bin/env python3
"""Move PDP-6 DMA completion below Type-136 data service; no KA10 change."""
from pathlib import Path
import sys
r=Path(sys.argv[1])
def change(n,reps):
 p=r/n;s=p.read_text()
 for a,b in reps:
  assert s.count(a)==1,(n,a)
  s=s.replace(a,b)
 p.write_text(s)
p=r/'system/kernel/drivers/drm236_io.s';s=p.read_text();assert s.count('        .set    DRM_PI_LEVEL,2')==1;s=s.replace('        .set    DRM_PI_LEVEL,2','        .set    DRM_PI_LEVEL,4').replace('PI2','PI4');p.write_text(s)
# The GE leaf is the last existing PI4 handler. Fall through to one
# relocatable JRST tail on either idle or serviced input.
change('system/kernel/drivers/ge_io.s',[
 ('        .globl ge_pi_handler','        .globl ge_pi_handler\n        .globl ge_pi_tail_v159'),
 ('        jrst pdp10_pi_handler_return\n        skipe ge_rx_word','        jrst ge_pi_tail_v159\n        skipe ge_rx_word'),
 ('ge_pi_gtyi_disable:\n        cono 0070,0\n        jrst pdp10_pi_handler_return','ge_pi_gtyi_disable:\n        cono 0070,0\nge_pi_tail_v159:\n        jrst pdp10_pi_handler_return')])
change('system/kernel/modules/module_minit.c',[
 ('#define GE_X_PUTCHAR            2U','#define GE_X_PUTCHAR            2U\n#define GE_X_PI_TAIL            3U'),
 ('#define DRM_NATIVE_PI_LEVEL       2U','#ifdef DAIMOS_KA10\n#define DRM_NATIVE_PI_LEVEL       2U\n#else\n/* DMA completion must not delay the Type-136 PI3 word transfer. */\n#define DRM_NATIVE_PI_LEVEL       4U\n#endif'),
 ('minit_export(name, base, GE_X_HANDLER), 0U);','minit_export(name, base, GE_X_HANDLER),\n            minit_export(name, base, GE_X_PI_TAIL));')])
change('system/boot/pdp6/Makefile',[
 ('-N ge_mres_package -X ge_pi_handler -X ge_getchar -X ge_putchar \\', '-N ge_mres_package -X ge_pi_handler -X ge_getchar -X ge_putchar -X ge_pi_tail_v159 \\')])
p=r/'system/kernel/drivers/drm236.h';s=p.read_text();p.write_text(s.replace('PI2','PI4'))
