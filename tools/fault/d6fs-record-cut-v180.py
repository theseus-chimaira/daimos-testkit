#!/usr/bin/env python3
"""Insert four marker-controlled post-I/O HALTs in a private D6FS assembly copy.
No production state or normal source changes. The test only stops after
successful production operations, never substitutes a mock write result.
"""
import argparse
from pathlib import Path

MARKERS = {'stage': '0234500000001', 'first': '0234500000002',
           'last': '0234500000003', 'publish': '0234500000004'}


def insert_once(source, anchor, code):
    if source.count(anchor) != 1:
        raise ValueError('unexpected production anchor: '+anchor)
    return source.replace(anchor, anchor+code, 1)


def inject(source):
    # The flag on the provider frame scopes these cuts to explicit records.
    source = insert_once(source,
        '        pushj   17,d6fs_provider_resize_fcb\n        jumpn   1,d6fs_provider_write_words_fail\n',
        '        skipn   -037(17)\n        jrst    rec_cut_stage_done_v180\n'
        '        move    2,-2(17)\n        move    2,(2)\n'
        '        camn    2,['+MARKERS['stage']+']\n        halt    .\n'
        'rec_cut_stage_done_v180:\n')
    # AC13 is the original source, AC15 is words consumed. The seed has
    # 124 words, hence exactly 4 then 31 words consumed on this append.
    source = insert_once(source,
        '        pushj   17,d6fs_reader_commit_cache\n        jumpn   1,d6fs_reader_rw_fail\n',
        '        caie    015,4\n        jrst    rec_cut_last_v180\n'
        '        move    0,(013)\n        camn    0,['+MARKERS['first']+']\n        halt    .\n'
        'rec_cut_last_v180:\n'
        '        caie    015,037\n        jrst    rec_cut_payload_done_v180\n'
        '        move    0,(013)\n        camn    0,['+MARKERS['last']+']\n        halt    .\n'
        'rec_cut_payload_done_v180:\n')
    source = insert_once(source,
        '        pushj   17,d6fs_reader_put_fcb\n        jumpn   1,d6fs_record_publish_failed_v172\n',
        '        skipn   -037(17)\n        jrst    rec_cut_publish_done_v180\n'
        '        move    2,-2(17)\n        move    2,(2)\n'
        '        camn    2,['+MARKERS['publish']+']\n        halt    .\n'
        'rec_cut_publish_done_v180:\n')
    return source


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source',type=Path)
    parser.add_argument('output',type=Path)
    args=parser.parse_args()
    args.output.write_text(inject(args.source.read_text()))


if __name__ == '__main__':
    main()
