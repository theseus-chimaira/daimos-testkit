#!/usr/bin/env python3
"""Extend the V180 private record-cut fixture to each allocation write.
The selector is one test-only word, active only for a marked record call.
No production state is modified. Successful actual backing operations
are required before every injected processor HALT.
"""
import argparse
from pathlib import Path
import runpy


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    v180 = runpy.run_path(str(Path(__file__).with_name('d6fs-record-cut-v180.py')))
    insert = v180['insert_once']
    source = v180['inject'](args.source.read_text())
    source = insert(source, 'd6fs_record_flagged_v172:\n',
        '        setzm   rec_cut_alloc_mode_v182\n'
        '        move    5,-2(17)\n        move    5,(5)\n'
        '        sub     5,[0234500000000]\n'
        '        cail    5,5\n        caile   5,7\n'
        '        jrst    rec_cut_alloc_ready_v182\n'
        '        movem   5,rec_cut_alloc_mode_v182\n'
        'rec_cut_alloc_ready_v182:\n')
    source = insert(source, 'd6fs_provider_write_words_done:\n',
        '        setzm   rec_cut_alloc_mode_v182\n')
    source = insert(source,
        '        pushj   17,d6fs_reader_commit_cache\n        jumpn   1,d6fs_freemap_set_fail\n',
        '        move    0,rec_cut_alloc_mode_v182\n'
        '        cain    0,6\n        halt    .\n')
    # Tail call -> real call, with successful return required for HALT.
    for name, mode in [('d6fs_summary_commit',7),('d6fs_reader_zero_block',5)]:
        pos = source.index(name+':\n')
        end = source.index('        jrst    d6fs_reader_commit_cache\n',pos)
        suffix = 'rec_cut_'+str(mode)+'_done_v182'
        source = source[:end] + source[end:].replace('        jrst    d6fs_reader_commit_cache\n',
            '        pushj   17,d6fs_reader_commit_cache\n'
            '        jumpn   1,'+suffix+'\n'
            '        move    0,rec_cut_alloc_mode_v182\n'
            '        cain    0,'+str(mode)+'\n        halt    .\n'+suffix+':\n        popj    17,\n',1)
    source += '\n        .data\nrec_cut_alloc_mode_v182:\n        .word 0\n'
    args.output.write_text(source)


if __name__ == '__main__':
    main()
