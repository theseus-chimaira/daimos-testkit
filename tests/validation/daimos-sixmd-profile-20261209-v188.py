#!/usr/bin/env python3
"""Validate the live native SIXMD inventory and reject malformed declarations.

Compile the source checker, rather than silently testing an older installed
binary. Optional assembly and external source manuals use the same profile.
"""
import os
from pathlib import Path
import re
import subprocess
import tempfile


def main():
    root = Path(os.environ['DAIMOS_REPO']).resolve()
    das = Path(os.environ.get('DAS_REPO', str(root.parent / 'das')))
    tools = Path(os.environ.get('DAIMOS_TOOLS_REPO', str(root.parent / 'daimos-tools')))
    tmp = Path(os.environ.get('TMPDIR') or str(Path.home() / 'tmp'))
    tmp.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix='sixmd-profile-v188.', dir=tmp))
    print('SIXMD evidence:', work, flush=True)
    checker = work / 'sixmd-check-v188'
    subprocess.run([os.environ.get('HOST_CC', 'cc'), '-std=c99', '-O2', '-Wall',
                    '-Wextra', '-Werror', str(root / 'tools/host/sixmd-check.c'),
                    str(root / 'userland/libhelp/sixmd-desc-v189.c'),
                    '-o', str(checker)], check=True)
    main_pages = sorted((root / 'userland/manual').glob('*.SIXMD'))
    optional = root / 'userland/optional/asmutils'
    opt_pages = sorted((optional / 'manual').glob('*.SIXMD'))
    installed = set(re.findall(r'\$\(CP\)\s+([A-Z0-9.]+)\s+\$\(EXEC\)/',
                               (optional / 'Makefile').read_text(encoding='ascii')))
    assert {p.stem for p in opt_pages} == installed | {'ASMUTILS'}, 'stale/missing optional manual'
    external = [das / 'DAS.SIXMD'] + [tools / (n + '.SIXMD') for n in ('DARC','DLINK','OBJDUMP')]
    for p in main_pages + opt_pages + external:
        subprocess.run([str(checker), str(p), p.stem], check=True)
        content = p.read_text(encoding='ascii')
        if p.stem not in ('ASMUTILS', 'MKSWAP'):
            headings = re.findall(r'(?m)^## (.*)$', content)
            assert headings[0] in ('@?OPTIONS','@?OPTIONS ONCE','@?OPTIONS ANYWHERE','OPTIONS'), p
            assert headings[1] in ('@?OPERANDS','OPERANDS'), p
            assert 'DESCRIPTION' in headings, p
            assert '@?EXIT STATUS' in headings or 'EXIT STATUS' in headings, p
    print('PASS inventory:', len(main_pages), 'main,', len(opt_pages), 'optional,', len(external), 'external')
    title = '%SIXMD 1\n# @?DEMO - TEST COMMAND\n\n'
    opts = '## @?OPTIONS\n\n### @?-A - FLAG\n\n### @?-O FILE - OUTPUT\n\n### @?-- - END OPTIONS\n\n'
    operands = '## @?OPERANDS\n\n### @?SOURCE FILE\n\n### @?[DEST PATH...]\n\n'
    rest = '## DESCRIPTION\n\nTEXT @A @@ \\@ \\*\n\n## @?EXIT STATUS\n\n### @?0 - SUCCESS\n\n### @?1 - ERROR\n'
    positive = title + opts + operands + rest
    cases = {
        'valid': (positive, True),
        'valid_once': (positive.replace('@?OPTIONS','@?OPTIONS ONCE'),True),
        'valid_anywhere': (positive.replace('@?OPTIONS','@?OPTIONS ANYWHERE'),True),
        'empty_policy': (title+'## @?OPTIONS ONCE\nNONE.\n'+operands+rest,False),
        'valid_crlf': (positive.replace('\n','\r\n'), True),
        'valid_no_final_newline': (positive.rstrip('\n'), True),
        'valid_none': (title+'## @?OPTIONS\n\nNONE.\n\n## @?OPERANDS\n\nNONE.\n'+rest,True),
        'valid_complex': (title+'## OPTIONS\n\n### --LONG\n\n## OPERANDS\n\n### [COUNT NUMBER] [FILE]\n'+rest,True),
        'unknown_class': (positive.replace('-O FILE','-O THING'),False),
        'duplicate_option': (positive.replace('-O FILE','-A FILE'),False),
        'invalid_option': (positive.replace('-A - FLAG','-ABC - FLAG'),False),
        'no_summary': (positive.replace('-A - FLAG','-A'),False),
        'optional_value': (positive.replace('-O FILE','-O [FILE]'),False),
        'long_semantic': (positive.replace('-A - FLAG','--LONG - FLAG'),False),
        'end_marker_value': (positive.replace('-- - END','-- FILE - END'),False),
        'unknown_operand': (positive.replace('SOURCE FILE','SOURCE THING'),False),
        'space_ellipsis': (positive.replace('PATH...]','PATH ...]'),False),
        'required_after_optional': (positive.replace('SOURCE FILE','[SOURCE FILE]').replace('[DEST PATH...]','DEST PATH'),False),
        'after_repeat': (positive.replace('SOURCE FILE','SOURCE FILE...'),False),
        'unanchored_entry': (positive.replace('### @?SOURCE','### SOURCE'),False),
        'stray_anchor': (positive.replace('TEXT @A','TEXT @?'),False),
        'lowercase': (positive.replace('TEXT','Text'),False),
        'tab': (positive.replace('TEXT','TEXT\t'),False),
        'embedded_nul': (positive.replace('TEXT','TEXT\x00INVALID'),False),
        'long_line': (positive.replace('TEXT','X'*256),False),
        'duplicate_status': (positive.replace('@?1 - ERROR','@?0 - ERROR'),False),
        'status_range': (positive.replace('@?1 - ERROR','@?256 - ERROR'),False),
        'bad_status': (positive.replace('@?1 - ERROR','@?OTHER - ERROR'),False),
        'bad_title': (positive.replace('DEMO - TEST COMMAND','DEMO WORD - TEST COMMAND'),False),
        'duplicate_section': (positive.replace('## DESCRIPTION','## @?OPTIONS\n\nNONE.\n\n## DESCRIPTION'),False),
        'section_reset': (positive.replace('## @?OPERANDS','## DESCRIPTION'),False),
        'empty_section': (title+'## @?OPTIONS\n\n'+operands+rest,False),
        'none_and_entry': (positive.replace('## @?OPTIONS\n\n','## @?OPTIONS\n\nNONE.\n\n'),False),
        'misspelled_section': (positive.replace('@?OPERANDS','@?OPERAND'),False),
        'bad_magic': (positive.replace('%SIXMD 1','%SIXMD 2'),False),
    }
    for name,(source,valid) in cases.items():
        path=work/(name+'.SIXMD');path.write_bytes(source.encode('ascii'))
        result=subprocess.run([str(checker),str(path),'DEMO'],capture_output=True,text=True)
        assert (result.returncode==0)==valid,(name,result.returncode,result.stderr)
    print('PASS',len(cases),'profile controls')


if __name__ == '__main__':
    main()
