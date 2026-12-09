#!/usr/bin/env python3
"""Independent SIXMD declaration oracle and packed descriptor corpus.

The native fixture exercises exactly the emitted words and their decoded
fields. Unsupported grammars must return status 3 with no output.
"""
import collections
import os
from pathlib import Path
import subprocess
import sys

CLASSES = ('FILE','DIR','PATH','COMMAND','USER','DEVICE','PROCESS','NUMBER','STRING')


def expected(path):
    sections = set()
    section = ''
    options, operands, end = [], [], 0
    for line in path.read_text(encoding='ascii').splitlines():
        if line.startswith('## '):
            section = line[3:]
            sections.add(section)
        if not line.startswith('### @?'):
            continue
        label = line[6:]
        if section.startswith('@?OPTIONS'):
            fields = label.split(' - ',1)[0].split()
            if fields[0] == '--':
                end = 1
                continue
            options.append(((ord(fields[0][1])-32)<<6) |
                           (CLASSES.index(fields[1])+1 if len(fields)>1 else 0))
        if section == '@?OPERANDS':
            optional = label.startswith('[')
            label = label.strip('[]')
            repeat = label.endswith('...')
            label = label.removesuffix('...')
            operands.append(CLASSES.index(label.split()[-1])+1+16*optional+32*repeat)
    if '@?OPTIONS ONCE' in sections: end |= 2
    if '@?OPTIONS ANYWHERE' in sections: end |= 4
    if not any(x in sections for x in ('@?OPTIONS','@?OPTIONS ONCE','@?OPTIONS ANYWHERE')) or '@?OPERANDS' not in sections or len(operands)>23:
        return None
    return options, operands, end


def main():
    root = Path(os.environ['DAIMOS_REPO']).resolve()
    work, tool = map(Path,sys.argv[1:])
    sources = [root/'userland/manual',root/'userland/optional/asmutils/manual',
               Path(os.environ.get('DAS_REPO',str(root.parent/'das'))),
               Path(os.environ.get('DAIMOS_TOOLS_REPO',str(root.parent/'daimos-tools')))]
    corpus, stats, declined, total = [], collections.Counter(), [], 0
    for directory in sources:
        for path in sorted(directory.glob('*.SIXMD')):
            want = expected(path)
            result = subprocess.run([str(tool),'--descriptor-v189',str(path),path.stem],capture_output=True)
            if want is None:
                assert result.returncode==3 and not result.stdout and not result.stderr,path
                declined.append(path)
                continue
            assert result.returncode==0 and not result.stderr,(path,result.stderr)
            raw=result.stdout
            assert len(raw)%8==0 and raw,path
            words=[int.from_bytes(raw[i:i+8],'little') for i in range(0,len(raw),8)]
            assert all(x < 1<<36 for x in words),path
            h=words[0];o=(h>>8)&63;a=(h>>3)&31
            assert h>>18==sum((ord(c)-32)<<(6*(2-i)) for i,c in enumerate('SCD')),path
            assert (h>>14)&15==2 and h&6!=6,path
            opts,args,end=want
            assert (o,a,h&7)==(len(opts),len(args),end),path
            assert len(words)==1+(o+2)//3+(a+5)//6,path
            for i,v in enumerate(opts):
                assert (words[1+i//3]>>(24-12*(i%3)))&4095==v,path
            for i,v in enumerate(args):
                assert (words[1+(o+2)//3+i//6]>>(30-6*(i%6)))&63==v,path
            corpus.extend([len(words)]+words+opts+args)
            stats[len(words)]+=1;total+=len(words)
    assert stats and declined
    # Positive boundary fixture and invalid source (must emit no prefix).
    title='%SIXMD 1\n# @?DEMO - BOUNDARY\n## @?OPTIONS\n'
    flags=''.join('### @?-%s - FLAG\n'%ch for ch in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789')
    operands='## @?OPERANDS\n'+'### @?FILE\n'*23
    p=work/'boundary.SIXMD';p.write_text(title+flags+operands,encoding='ascii')
    for suffix,rc,n in [('',0,17),('### @?FILE\n',3,0),('### @?BOGUS\n',1,0)]:
        p.write_text(title+flags+operands+suffix,encoding='ascii')
        r=subprocess.run([str(tool),'--descriptor-v189',str(p),'DEMO'],capture_output=True)
        assert r.returncode==rc and len(r.stdout)==8*n,(suffix,r.returncode,r.stderr)
    with (work/'sixmd-desc-corpus-v189.h').open('w',encoding='ascii') as f:
        f.write('static const unsigned int corpus_count_v189 = %dU;\n'%sum(stats.values()))
        f.write('static const unsigned long corpus_v189[] = {\n')
        for i in range(0,len(corpus),6):
            f.write('    '+', '.join('0%oUL'%x for x in corpus[i:i+6])+',\n')
        f.write('};\n')
    print('PASS %d descriptors / %d words / %d declined; distribution %s' %
          (sum(stats.values()),total,len(declined),sorted(stats.items())))
    print('PASS maximum and malformed/oversized source controls')
    (work/'inventory.txt').write_text('\n'.join(str(p) for p in declined)+'\n')


if __name__=='__main__':
    main()
