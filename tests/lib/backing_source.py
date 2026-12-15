"""Select the actual backing transfer and mapper entry for native fixtures.

Old fixtures call the installed transfer directly; alias only its public
entry names, never substitute any instruction or provider behavior.
"""
from pathlib import Path


def backing_source(kernel, configuration=False):
    kernel = Path(kernel)
    fixed = (kernel / 'fs/fs_mres.s').read_text()
    moved = kernel / 'storage/backstore_io.s'
    end = fixed.index('blockset_tail_blocks:\n')
    start = fixed.index('blockset_direct_configure:\n' if configuration else
                        'backstore_read:\n')
    if not moved.exists():
        return fixed[start:end]
    transfer = moved.read_text().replace('backstore_mres_read', 'backstore_read').replace('backstore_mres_write', 'backstore_write')
    mapper = fixed[fixed.index('blockset_runtime_service_call:\n'):end]
    config = fixed[start:fixed.index('        ; Disk-SWAP is optional.')] if configuration else ''
    return config + '\n' + mapper + '\n' + transfer


def check_swap_halt(report, labels):
    """Require the existing BACKSTORE-specific fail-stop instruction."""
    import re
    report, labels = (Path(s).read_text() for s in (report, labels))
    match = re.search(r'HALT instruction, PC: ([0-7]{6})', report)
    assert match, 'native PDP-6 not halted'
    symbols = dict(re.findall(r'(?m)^(\S+)\s+([0-7]{6})\s*$', labels))
    pc = match.group(1)
    assert pc == symbols['kcore_critical_media_swap_halt'], (
        'wrong BACKSTORE HALT PC: ' + pc)
    assert pc != symbols['kcore_critical_media_root_halt']
    assert pc != symbols['kcore_critical_media_bad_reason']
    return pc


if __name__ == '__main__':
    import sys
    print(backing_source(sys.argv[1], configuration=True), end='')
