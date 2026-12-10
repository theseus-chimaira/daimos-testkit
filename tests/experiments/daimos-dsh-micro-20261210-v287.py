#!/usr/bin/env python3
"""Compare small lexer/parser reductions with unchanged admitted records."""
from pathlib import Path
import shutil,sys
src,dst=map(Path,sys.argv[1:3]);v=sys.argv[3].split(',');shutil.copytree(src,dst,symlinks=True);d=dst/'userland/dsh'
if 'append' in v:
 p=d/'dsh_lex.c';s=p.read_text();old='''                        rc = dsh_s6_append(&t->text, ch);
                        if (rc != DSH_OK)
                                return rc;
                        continue;
                }
                if (ch == ' ' || dsh_operator(ch))
                        break;
                pos++;''';assert s.count(old)==1;s=s.replace(old,'''                } else {
                        if (ch == ' ' || dsh_operator(ch)) break;
                        pos++;
                }''');p.write_text(s)
if 'mask' in v:
 p=d/'dsh_lex.c';s=p.read_text();old='''                                        dsh_mask_set(&t->literal_mask,t->text.len);
                                        dsh_mask_set(&t->quote_mask,t->text.len);
                                } else {
                                        pos++;
                                        dsh_mask_set(&t->quote_mask, t->text.len);
                                        if (quote == '\\'')
                                                dsh_mask_set(&t->literal_mask, t->text.len);
                                }''';assert s.count(old)==1;s=s.replace(old,'''                                        dsh_mask_set(&t->literal_mask,t->text.len);
                                } else {
                                        pos++;
                                        if (quote == '\\'')
                                                dsh_mask_set(&t->literal_mask, t->text.len);
                                }
                                dsh_mask_set(&t->quote_mask,t->text.len);''');p.write_text(s)
if 'subst' in v:
 p=d/'dsh_postfix_parse_v197.c';s=p.read_text();old='''                                if (parts++ != 0U &&
                                    dsh_s6_append(&command, ' ') != 0)
                                        return DSH_E_OVERFLOW;
                                if (dsh_s6_append_record(&command, t) != 0)
                                        return DSH_E_OVERFLOW;''';assert s.count(old)==1;s=s.replace(old,'''                                if ((parts++ && dsh_s6_append(&command,' ')) ||
                                    dsh_s6_append_record(&command,t)) return DSH_E_OVERFLOW;''');p.write_text(s)
if 'token' in v:
 p=d/'dsh_s6.c';s=p.read_text();old='''        t->type = DSH_T_EOF;
        dsh_s6_clear(&t->text);
        dsh_mask_clear(&t->literal_mask);
        dsh_mask_clear(&t->quote_mask);''';assert s.count(old)==1;s=s.replace(old,'''#ifdef DSH_NATIVE_S6
        __builtin_memset(t,0,sizeof(*t));
#else
'''+old+'\n#endif');p.write_text(s)
if len(sys.argv)>4:
 n=int(sys.argv[4]);assert 32<=n<=830;p=d/'dsh_heap.c';s=p.read_text();assert s.count('#define DSH_RESERVE_V276_WORDS 771U')==1;p.write_text(s.replace('#define DSH_RESERVE_V276_WORDS 771U',f'#define DSH_RESERVE_V276_WORDS {n}U'))
