#!/usr/bin/env python3
"""Independent index/descriptor oracle and bounded-reader test corpus."""
import os
from pathlib import Path
import subprocess
import sys


def words(raw):
    assert len(raw) % 8 == 0
    result = [int.from_bytes(raw[i:i+8], 'little') for i in range(0,len(raw),8)]
    assert all(w < 1<<36 for w in result)
    return result


def key(name):
    text = name.ljust(24)
    assert len(text)==24
    return [sum((ord(c)-32)<<(30-6*j) for j,c in enumerate(text[i:i+6])) for i in range(0,24,6)]


def main():
    root=Path(os.environ['DAIMOS_REPO']);work,tool=map(Path,sys.argv[1:]);sources=sorted((root/'userland/manual').glob('*.SIXMD'))+[Path(os.environ.get('DAS_REPO',str(root.parent/'das')))/'DAS.SIXMD']
    # Real binary-search hits exercise unsigned ordering and all four
    # name words, including keys differing only in the final character.
    for name in ('0SIXMDTEST','A'*23+'0','A'*23+'1'):
        p=work/(name+'.SIXMD')
        p.write_text('%SIXMD 1\n# @?'+name+' - TEST\n## @?OPTIONS\nNONE.\n## @?OPERANDS\nNONE.\n',encoding='ascii')
        sources.append(p)
    expected={}
    for p in sources:
        r=subprocess.run([tool,'--descriptor',p,p.stem],capture_output=True)
        assert r.returncode in (0,3) and not r.stderr,p
        if r.returncode==0:expected[p.stem]=words(r.stdout)
        else:assert not r.stdout
    raw=subprocess.check_output([tool,'--bundle',*sources]);data=words(raw);n=len(expected);assert data[0]==(0o634342<<18)|(1<<14)|n
    assert raw==subprocess.check_output([tool,'--bundle',*reversed(sources)])
    pos=1+5*n;tests=[]
    for i,(name,desc) in enumerate(sorted(expected.items())):
        k=key(name);entry=data[1+5*i:6+5*i];assert entry[:4]==k;assert entry[4]==(len(desc)<<18)|pos;assert data[pos:pos+len(desc)]==desc
        tests.append(k+[pos,len(desc)]);pos+=len(desc)
    assert pos==len(data)
    # Declined pages, absent keys, empty bundle and full-length key boundaries.
    for p in sources:
        if p.stem not in expected:tests.append(key(p.stem)+[0,0])
    tests.extend(key(s)+[0,0] for s in ('0','ZZZZZZZZZZZZZZZZZZZZZZZZ','MISSING-V192'))
    title='%SIXMD 1\n# @?DEMO - TEST\n## @?OPTIONS\nNONE.\n## @?OPERANDS\nNONE.\n'
    p=work/'DEMO.SIXMD';p.write_text(title,encoding='ascii')
    r=subprocess.run([tool,'--bundle',p,p],capture_output=True);assert r.returncode!=0 and not r.stdout
    p.write_text(title.replace('NONE.','### @?-O BAD - BAD VALUE',1),encoding='ascii');r=subprocess.run([tool,'--bundle',*sources,p],capture_output=True);assert r.returncode!=0 and not r.stdout
    # Duplicate names are rejected even when unsupported.
    declined=next(p for p in sources if p.stem not in expected);r=subprocess.run([tool,'--bundle',declined,declined],capture_output=True);assert r.returncode!=0 and not r.stdout
    empty=words(subprocess.check_output([tool,'--bundle',declined]));assert empty==[0o634342<<18|1<<14]
    full=work/('A'*24+'.SIXMD');full.write_text(title.replace('DEMO','A'*24),encoding='ascii');f=words(subprocess.check_output([tool,'--bundle',full]));assert f[1:5]==key('A'*24)
    (work/'COMPLETE.V192.bin').write_bytes(raw)
    with (work/'sixmd-bundle-corpus-v192.h').open('w',encoding='ascii') as f:
        f.write('static const unsigned long corpus_v192[] = {\n')
        for i in range(0,len(data),6):f.write('    '+', '.join('0%oUL'%w for w in data[i:i+6])+',\n')
        f.write('};\n#define CORPUS_WORDS_V192 %dU\n'%len(data))
        f.write('static const unsigned long cases_v192[][6] = {\n')
        for row in tests:f.write('    {'+', '.join('0%oUL'%w for w in row)+'},\n')
        f.write('};\n#define CASES_V192 %dU\n#define PRESENT_V192 %dU\n'%(len(tests),n))
    print('PASS %d names, %d payload words, %d bundle words, %d lookup cases'%(n,len(data)-1-5*n,len(data),len(tests)))
    print('PASS deterministic ordering, declined pages, duplicate and malformed controls')


if __name__=='__main__':main()
