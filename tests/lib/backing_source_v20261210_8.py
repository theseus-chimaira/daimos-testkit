"""Select the actual backing transfer and mapper entry for native fixtures.

Old fixtures call the installed transfer directly; alias only its public
entry names, never substitute any instruction or provider behavior.
"""
from pathlib import Path


def backing_source(kernel, configuration=False):
    kernel = Path(kernel)
    fixed = (kernel / 'fs/fs_mres.s').read_text()
    moved = kernel / 'storage/backstore_io_v20261210_8.s'
    end = fixed.index('blockset_tail_blocks:\n')
    start = fixed.index('blockset_direct_configure:\n' if configuration else
                        'backstore_read:\n')
    if not moved.exists():
        return fixed[start:end]
    transfer = moved.read_text().replace('backstore_mres_read_v20261210_8', 'backstore_read').replace('backstore_mres_write_v20261210_8', 'backstore_write')
    mapper = fixed[fixed.index('blockset_runtime_service_call:\n'):end]
    config = fixed[start:fixed.index('        ; Disk-SWAP is optional.')] if configuration else ''
    return config + '\n' + mapper + '\n' + transfer


if __name__ == '__main__':
    import sys
    print(backing_source(sys.argv[1], configuration=True), end='')
