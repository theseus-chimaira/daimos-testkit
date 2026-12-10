#!/usr/bin/env python3
"""Compare compact parser and parameter expansion code paths."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3].split(',');shutil.copytree(src,dst,symlinks=True);d=dst/'userland/dsh'
if 'stop' in v:
 p=d/'dsh_postfix_parse_v197.c';s=p.read_text();old='return kw != 0U && (stops & (1U << kw)) != 0U;';assert s.count(old)==1;s=s.replace(old,'return (stops & ~1U & (1U << kw)) != 0U;');p.write_text(s)
if 'finish' in v:
 p=d/'dsh_postfix_parse_v197.c';s=p.read_text();old='''        *out=p->words;
        p->body[p->words]=h|
            ((kword_t)(p->words-start+1U)<<5U)|
            ((kword_t)count<<15U);
        ++p->words;''';assert s.count(old)==1;s=s.replace(old,'''        unsigned int at=p->words++;
        *out=at;
        p->body[at]=h|((kword_t)(at-start+1U)<<5U)|((kword_t)count<<15U);''');p.write_text(s)
if 'depth' in v:
 p=d/'dsh_postfix_parse_v197.c';s=p.read_text();old='''                if(kw>=DSH_K_IF && kw<=DSH_K_BEGIN) ++p->depth;
                else if(kw>=DSH_K_FI && kw<=DSH_K_END)''';assert s.count(old)==1;s=s.replace(old,'''                if(kw && kw<=DSH_K_BEGIN) ++p->depth;
                else if(kw<=DSH_K_END && kw>=DSH_K_FI)''');p.write_text(s)
if 'special' in v:
 p=d/'dsh_env.c';s=p.read_text();old='''                if (ch == '?') {
                        ++i;
                        if (dsh_append_uint(out, st->status) != 0)
                                return -1;
                        goto mark_quotes;
                }
                if (ch == '#') {
                        ++i;
                        if (dsh_append_uint(out, st->argc) != 0)
                                return -1;
                        goto mark_quotes;
                }''';assert s.count(old)==1;s=s.replace(old,'''                if (ch == '?' || ch == '#') {
                        ++i;
                        if (dsh_append_uint(out,ch=='?'?st->status:st->argc) != 0)
                                return -1;
                        goto mark_quotes;
                }''');p.write_text(s)
if 'positional' in v:
 p=d/'dsh_env.c';s=p.read_text();old='''                        if (n == 0U) {
                                if (dsh_s6_append_s6(out, &st->identity) != 0)
                                        return -1;
                        } else if (n <= st->argc &&
                            dsh_append_arg(out, st, n - 1U) != 0)
                                return -1;''';assert s.count(old)==1;s=s.replace(old,'''                        if (n <= st->argc &&
                            (n==0U?dsh_s6_append_s6(out,&st->identity):
                            dsh_append_arg(out,st,n-1U)) != 0) return -1;''');p.write_text(s)
if 'at' in v:
 p=d/'dsh_env.c';s=p.read_text();old='''                                if (a != 0U &&
                                    dsh_s6_append(out, ' ') != 0)
                                        return -1;
                                if (dsh_append_arg(out, st, a) != 0)
                                        return -1;''';assert s.count(old)==1;s=s.replace(old,'''                                if ((a && dsh_s6_append(out,' ')) ||
                                    dsh_append_arg(out,st,a)) return -1;''');p.write_text(s)
if 'quote' in v:
 p=d/'dsh_lex.c';s=p.read_text();old='if (dsh_line_get(line, pos) != quote)';assert s.count(old)==1;s=s.replace(old,'if (ch != quote)');p.write_text(s)
if 'fragment' in v:
 p=d/'dsh_lex.c';s=p.read_text();s=s.replace('        unsigned int had_fragment;\n','').replace('        had_fragment = 0U;\n','');import re;s,n=re.subn(r'^ +had_fragment = 1U;\n','',s,flags=re.M);assert n==3;s=s.replace('t->text.len == 0U && !had_fragment','t->text.len == 0U && !DSH_TOKEN_QUOTED(t)');p.write_text(s)
if 'escape' in v:
 p=d/'dsh_lex.c';s=p.read_text();a=s.index('                                        if (next ==');b=s.index('                                } else {\n                                        pos++;',a);s=s[:a]+"""                                        if (next == '"' || next == '\\\\' || next == '$') {
                                                ch = next;
                                                pos += 2U;
                                        } else ++pos;
                                        dsh_mask_set(&t->literal_mask,t->text.len);
                                        dsh_mask_set(&t->quote_mask,t->text.len);
"""+s[b:];p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=830;p=d/'dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 750U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 750U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
