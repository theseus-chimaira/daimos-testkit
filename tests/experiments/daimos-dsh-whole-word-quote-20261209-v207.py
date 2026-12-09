#!/usr/bin/env python3
"""Build a private minimal-only source variant; never edit DAIMOS."""
from pathlib import Path
import shutil
import sys

repo, root = map(Path, sys.argv[1:])
assert not root.exists()
root.mkdir()
(root/'system').symlink_to(repo/'system', target_is_directory=True)
u=root/'userland'
u.mkdir()
for p in (repo/'userland').iterdir():
    if p.name=='dsh':
        shutil.copytree(p,u/p.name)
    elif p.name=='Makefile':
        shutil.copy2(p,u/p.name)
    else:
        (u/p.name).symlink_to(p, target_is_directory=p.is_dir())

d=u/'dsh'
p=d/'dsh_env.c'
s=p.read_text()
a=s.index('static int\ndsh_expand_range(')
b=s.index('static int\ndsh_expand(',a)
t=s[a:b].replace('        unsigned int begin;\n','').replace('        int quoted;\n','')
t=t.replace('                quoted = out_quote_mask != 0 && dsh_mask_test(&masks[1], i - 1U);\n','')
t=t.replace('                        begin = out->len;\n','').replace('                begin = out->len;\n','')
t=t.replace('goto mark_quotes;','continue;')
a2=t.index('mark_quotes:')
t=t[:a2]+t[t.index('        }\n        return 0;',a2):]
t=t.replace('        (void)depth;','        (void)depth;\n        (void)out_quote_mask;')
s=s[:a]+t+s[b:]
p.write_text(s)
p=d/'dsh_lex.c'
s=p.read_text()
# The lexical quoted flag and empty-quote marker remain. Only the
# per-character glob mask is removed; literal dollars still work.
s='\n'.join(l for l in s.split('\n') if 'dsh_mask_set(&t->quote_mask' not in l)
p.write_text(s)
p=d/'dsh_exec.c'
s=p.read_text()
# No per-character wildcard mask in this experiment. Whole words with
# any quoted fragment are literal patterns; aliases remain unquoted.
s=s.replace('const struct dsh_s6 *pattern,\n    const struct dsh_mask *quote_mask)','const struct dsh_s6 *pattern)')
s=s.replace('const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask);','const struct dsh_s6 *pattern);')
s=s.replace("if (!dsh_mask_test(quote_mask, pi) &&\n                            pc == '*')","if (pc == '*')")
s=s.replace("if ((!dsh_mask_test(quote_mask, pi) &&\n                            pc == '?') || pc == dsh_s6_get(value, vi))","if (pc == '?' || pc == dsh_s6_get(value, vi))")
s=s.replace("dsh_s6_get(pattern, pi) == '*' &&\n            !dsh_mask_test(quote_mask, pi)","dsh_s6_get(pattern, pi) == '*'")
s=s.replace('struct dsh_mask *quote_masks)','kword_t *quotes)',1)
s=s.replace('                quote_masks[replc + rest] = quote_masks[rest + 1U];\n','')
s=s.replace('        v->argc += replc;','        *quotes=(*quotes>>1U)<<replc;\n        v->argc += replc;',1)
s=s.replace('                dsh_mask_clear(&quote_masks[i++]);','                ++i;',1)
s=s.replace('dsh_has_wild(const struct dsh_s6 *s, const struct dsh_mask *quote_mask)','dsh_has_wild(const struct dsh_s6 *s)')
s=s.replace("if ((ch == '*' || ch == '?') &&\n                    !dsh_mask_test(quote_mask, i))","if (ch == '*' || ch == '?')")
s=s.replace('dsh_glob_walk(const struct dsh_s6 *pattern, const struct dsh_mask *quote_mask,','dsh_glob_walk(const struct dsh_s6 *pattern,')
s=s.replace('        struct dsh_mask component_mask;\n','').replace('        unsigned int bit;\n','',1)
s=s.replace('        dsh_mask_clear(&component_mask);\n        bit = 0U;\n','')
s=s.replace('                if (dsh_mask_test(quote_mask, pos))\n                        dsh_mask_set(&component_mask, bit);\n                ++bit;\n','')
s=s.replace('dsh_has_wild(&component, &component_mask)','dsh_has_wild(&component)').replace('dsh_wild_match(&name, &component, &component_mask)','dsh_wild_match(&name, &component)').replace('dsh_glob_walk(pattern, quote_mask, pos,','dsh_glob_walk(pattern, pos,')
s=s.replace('dsh_glob_argv(struct dsh_argv *v, const struct dsh_mask *quote_masks)','dsh_glob_argv(struct dsh_argv *v, kword_t quotes)').replace('if (!dsh_has_wild(&pattern, &quote_masks[i]))','if ((quotes&(1UL<<i)) || !dsh_has_wild(&pattern))').replace('dsh_glob_walk(&pattern, &quote_masks[i], j,','dsh_glob_walk(&pattern, j,')
s=s.replace('        struct dsh_mask quote_masks[DSH_MAX_ARGS];','        kword_t quotes=0;')
s=s.replace('                        dsh_mask_clear(&quote_masks[i]);\n','')
s=s.replace('dsh_expand_record(st, p, &word, &quote_masks[i])','dsh_expand_record(st, p, &word, 0)')
s=s.replace('                if (dsh_argv_insert(v, v->argc, &word) != 0)','                if (DSH_RECORD_QUOTED(p)) quotes|=1UL<<i;\n                if (dsh_argv_insert(v, v->argc, &word) != 0)',1)
s=s.replace('dsh_alias_expand(st, v, quote_masks)','dsh_alias_expand(st, v, &quotes)').replace('dsh_glob_argv(v, quote_masks)','dsh_glob_argv(v, quotes)')
s=s.replace('        struct dsh_mask pattern_quote;\n','').replace('dsh_expand_record(st, p, &pattern, &pattern_quote)','dsh_expand_record(st, p, &pattern, 0)').replace('dsh_wild_match(&value,&pattern,&pattern_quote)','(DSH_RECORD_QUOTED(p) ? dsh_s6_equal(&value,&pattern) : dsh_wild_match(&value,&pattern))')
p.write_text(s)
