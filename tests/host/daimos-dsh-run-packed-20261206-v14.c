/* Exercise production packed environment encoder, including padding,
 * boundaries and the synchronous RUN request ABI. */
#include <stdio.h>
#include <string.h>
#include "dsh_exec.c"

static kword_t block[DSH_RUN_WORDS + 2U];
static kword_t payload[2U * DSH_S6_MAX_WORDS];
static struct dsh_state state;
static struct dsh_s6 path, argv[2];
static unsigned int calls, stat_calls;
static int run_result = 23, stat_result = -1;
static kword_t captured[DSH_RUN_WORDS];

int dsys_run(struct sys_run_v2 *run)
{
        unsigned int i, n;
        kword_t *p = (kword_t *)run;
        ++calls;
        n = (unsigned int)(run->version_words & 0777777UL);
        if (n > DSH_RUN_WORDS) return -1;
        for (i = 0U; i < n; ++i) captured[i] = p[i];
        return run_result;
}
int dsys_stat(kword_t *p, struct vfs_stat *s)
{
        (void)s;
        ++stat_calls;
        if (p[0] != path.len || p[1] != path.words[0]) return -1;
        return stat_result;
}

static int make(struct dsh_s6 *s, const char *str)
{
        dsh_s6_clear(s);
        while (*str)
                if (dsh_s6_append(s, *str++) != 0) return -1;
        return 0;
}

int main(void)
{
        struct dsh_var v;
        struct dsh_s6 a, b, out;
        unsigned int nl, vl, i, j, n, used, pos, len, cases = 0;
        int ch, pid, rc;
        v.payload = payload;
        for (nl = 0; nl <= DSH_S6_MAX_CHARS; ++nl) {
                for (vl = 0; vl <= DSH_S6_MAX_CHARS; ++vl) {
                        dsh_s6_clear(&a); dsh_s6_clear(&b);
                        for (i = 0; i < nl; ++i)
                                dsh_s6_append(&a, 040 + (int)((i * 13 + nl) % 64));
                        for (i = 0; i < vl; ++i)
                                dsh_s6_append(&b, 040 + (int)((i * 17 + vl) % 64));
                        j = 0;
                        for (i = 0; i < (nl + 5U)/6U; ++i) payload[j++] = a.words[i];
                        for (i = 0; i < (vl + 5U)/6U; ++i) payload[j++] = b.words[i];
                        v.meta = DSH_VAR_EXPORTED | nl | ((kword_t)vl << DSH_VAR_VALUE_SHIFT);
                        len = nl + 1U + vl;
                        n = 1U + (len + 5U)/6U;
                        used = DSH_RUN_WORDS - n;
                        for (i = 0; i < DSH_RUN_WORDS + 2U; ++i) block[i] = 012345UL;
                        rc = dsh_append_env_record(block, &used, &v);
                        if (len > SYS_RUN_ARG_MAX_CHARS) {
                                if (rc == 0 || used != DSH_RUN_WORDS - n) return 1;
                                continue;
                        }
                        if (rc || used != DSH_RUN_WORDS || block[used-n] != len ||
                            block[used-n-1] != 012345UL || block[used] != 012345UL) return 2;
                        for (i = 0; i < (n-1U)*6U; ++i) {
                                if (i < nl) ch = dsh_s6_get(&a,i);
                                else if (i == nl) ch = '=';
                                else if (i < len) ch = dsh_s6_get(&b,i-nl-1U);
                                else ch = 040;
                                if (((block[used-n+1U+i/6U] >> (30U-6U*(i%6U))) & 077UL) != (kword_t)(ch-040)) return 3;
                        }
                        used = DSH_RUN_WORDS - n + 1U;
                        if (dsh_append_env_record(block,&used,&v) == 0 || used != DSH_RUN_WORDS-n+1U) return 4;
                        ++cases;
                }
        }
        make(&a,"PATH"); make(&b,"/X:/Y/"); make(&path,"/SYSTEM/EXEC/TRUE");
        make(&argv[0],"TRUE"); make(&argv[1],"ARG");
        payload[0] = a.words[0]; payload[1] = b.words[0];
        state.vars[2].meta = DSH_VAR_EXPORTED | 4UL | (6UL << DSH_VAR_VALUE_SHIFT);
        state.vars[2].payload = payload;
        state.vars[1].meta = 0400000000000UL | 1UL;
        if (dsh_launch_path(&state,&path,2U,argv,0,0,1,SYS_RUN_PGRP_NEW,0,&pid) || pid != 23 || calls != 1) return 5;
        if (captured[4] != 2 || captured[5] != 1 || captured[3] != 3 || captured[1] != SYS_RUN_PGRP_NEW) return 6;
        pos = SYS_RUN_V2_FIXED_WORDS;
        for (i = 0; i < 3; ++i) pos += 1U + ((unsigned int)captured[pos]+5U)/6U;
        if (dsh_s6_from_counted(&out, captured+pos) || !dsh_s6_eq_text(&out,"PATH=/X:/Y/")) return 7;
        pos += 1U + (out.len+5U)/6U;
        if (captured[pos] != SYS_RUN_FD_MAP(0,0) || captured[pos+1] != SYS_RUN_FD_MAP(1,1) || captured[pos+2] != SYS_RUN_FD_MAP(2,2)) return 8;
        {
                kword_t r0[12],r1[12],*records[2], saved[DSH_RUN_WORDS];
                unsigned int words;
                words=(unsigned int)(captured[0]&0777777UL);
                for(i=0U;i<words;++i) saved[i]=captured[i];
                if(dsh_s6_pack(&argv[0],r0,12U) || dsh_s6_pack(&argv[1],r1,12U)) return 15;
                records[0]=r0; records[1]=r1;
                if(dsh_launch_path(&state,&path,2U,0,records,0,1,SYS_RUN_PGRP_NEW,0,&pid)) return 16;
                for(i=0U;i<words;++i) if(saved[i]!=captured[i]) return 17;
        }
        run_result = -1;
        if (dsh_launch_path(&state,&path,2U,argv,0,0,1,1,0,&pid) != DSH_NOT_FOUND || stat_calls != 1) return 9;
        stat_result = 0;
        if (dsh_launch_path(&state,&path,2U,argv,0,0,1,1,0,&pid) != 126 || stat_calls != 2) return 10;
        make(&a,":/X:/Y/:");
        if (dsh_make_path(&out,&a,0,0,&argv[0]) || !dsh_s6_eq_text(&out,"TRUE")) return 11;
        if (dsh_make_path(&out,&a,1,3,&argv[0]) || !dsh_s6_eq_text(&out,"/X/TRUE")) return 12;
        if (dsh_make_path(&out,&a,4,7,&argv[0]) || !dsh_s6_eq_text(&out,"/Y/TRUE")) return 13;
        printf("DSH packed RUN: %u accepted length pairs, all 4225 checked; request and path PASS\n", cases);
        return 0;
}
