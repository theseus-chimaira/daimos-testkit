/* Exercise production packed environment encoder, including padding,
 * boundaries and the synchronous RUN request ABI. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh_exec.c"

union dsh_transient dsh_transient;

static kword_t block[DSH_RUN_WORDS + 2U];
static kword_t payload[2U * DSH_S6_MAX_WORDS];
static struct dsh_state state;
static struct dsh_s6 path, argv[2];
static kword_t path_record[1U+DSH_S6_MAX_WORDS];
static kword_t r0[12], r1[12], *short_args[2] = { r0, r1 };
static unsigned int calls, stat_calls;
static unsigned int present = 7U, presence_calls;
int dsys_dup2(int fd, int dst)
{
        if (fd != dst || fd < 0 || fd > 2) abort();
        ++presence_calls;
        return present & (1U << fd) ? fd : -1;
}
static int run_result = 23, stat_result = -1;
static kword_t captured[DSH_RUN_WORDS];

/* Exact request allocation, with guard words and injected refusal. */
static kword_t wide[DSH_RUN_WORDS+2U];
static unsigned int allocated, alloc_calls, free_calls, refuse;
kword_t *dsh_heap_alloc(unsigned int words)
{
        ++alloc_calls;
        if (refuse || allocated || words > DSH_RUN_WORDS) return 0;
        allocated=words;
        wide[0]=wide[words+1U]=012345UL;
        return wide+1;
}
void dsh_heap_free(kword_t *p)
{
        if (p!=wide+1 || !allocated || wide[0]!=012345UL ||
            wide[allocated+1U]!=012345UL) abort();
        allocated=0U;
        ++free_calls;
}

int dsys_run(struct sys_run *run)
{
        unsigned int i, n;
        kword_t *p = (kword_t *)run;
        ++calls;
        n = (unsigned int)(run->version_words & 0777777UL);
        if (n > DSH_RUN_WORDS) return -1;
        if (n > DSH_RUN_LOCAL_WORDS) {
                if (p != wide+1 || n != allocated) abort();
        } else if (p != dsh_run_block || allocated) abort();
        for (i = 0U; i < n; ++i) captured[i] = p[i];
        return run_result;
}
/* An EXEC that returns always failed; capture its exact inline request. */
static unsigned int exec_calls;
int dsys_exec(struct sys_exec_args *req)
{
        unsigned int i, n = (unsigned int)(req->version_words & 0777777UL);
        kword_t *p = (kword_t *)req;
        ++exec_calls;
        if (n > DSH_RUN_WORDS) abort();
        if (n > DSH_RUN_LOCAL_WORDS) {
                if (p != wide+1 || n != allocated) abort();
        } else if (p != dsh_run_block || allocated) abort();
        for (i = 0U; i < n; ++i) captured[i] = p[i];
        return -1;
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

/* Pack the counted pathname explicitly rather than assuming that a
 * hosted struct has the native word layout. */
static int set_path(const char *text)
{
        return make(&path,text) ||
            dsh_s6_pack(&path,path_record,1U+DSH_S6_MAX_WORDS);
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
                        v.meta = DSH_VAR_EXPORTED | ((kword_t)nl << DSH_VAR_NAME_SHIFT) | ((kword_t)vl << DSH_VAR_VALUE_SHIFT);
                        len = nl + 1U + vl;
                        n = 1U + (len + 5U)/6U;
                        used = DSH_RUN_WORDS - n;
                        for (i = 0; i < DSH_RUN_WORDS + 2U; ++i) block[i] = 012345UL;
                        rc = dsh_append_env_record(block, DSH_RUN_WORDS, &used, &v);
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
                        if (dsh_append_env_record(block,DSH_RUN_WORDS,&used,&v) == 0 || used != DSH_RUN_WORDS-n+1U) return 4;
                        ++cases;
                }
        }
        make(&a,"PATH"); make(&b,"/X:/Y/"); set_path("/SYSTEM/EXEC/TRUE");
        make(&argv[0],"TRUE"); make(&argv[1],"ARG");
        if (dsh_s6_pack(&argv[0],r0,12U) || dsh_s6_pack(&argv[1],r1,12U)) return 15;
        payload[0] = a.words[0]; payload[1] = b.words[0];
        state.vars[2].meta = DSH_VAR_EXPORTED | (4UL << DSH_VAR_NAME_SHIFT) | (6UL << DSH_VAR_VALUE_SHIFT);
        state.vars[2].payload = payload;
        state.vars[1].meta = 0400000000000UL | (1UL << DSH_VAR_NAME_SHIFT);
        if (dsh_launch_path(&state,path_record,2U,short_args,0,1,SYS_RUN_PGRP_NEW,0,&pid) || pid != 23 || calls != 1) return 5;
        if (captured[4] != 2 || captured[5] != 1 || captured[3] != 3 || captured[1] != SYS_RUN_PGRP_NEW) return 6;
        pos = SYS_RUN_FIXED_WORDS;
        for (i = 0; i < 3; ++i) pos += 1U + ((unsigned int)captured[pos]+5U)/6U;
        if (dsh_s6_from_counted(&out, captured+pos) || !dsh_s6_eq_text(&out,"PATH=/X:/Y/")) return 7;
        pos += 1U + (out.len+5U)/6U;
        if (captured[pos] != SYS_RUN_FD_MAP(0,0) || captured[pos+1] != SYS_RUN_FD_MAP(1,1) || captured[pos+2] != SYS_RUN_FD_MAP(2,2)) return 8;
        /* Decode the actual emitted pathname and both argv records,
         * independently of the record builder. */
        pos = SYS_RUN_FIXED_WORDS;
        if (dsh_s6_from_counted(&out, captured+pos) ||
            !dsh_s6_eq_text(&out,"/SYSTEM/EXEC/TRUE")) return 16;
        pos += 1U+(out.len+5U)/6U;
        if (dsh_s6_from_counted(&out, captured+pos) ||
            !dsh_s6_eq_text(&out,"TRUE")) return 17;
        pos += 1U+(out.len+5U)/6U;
        if (dsh_s6_from_counted(&out, captured+pos) ||
            !dsh_s6_eq_text(&out,"ARG")) return 18;
        /* A wide request must use its exact size, not the maximum.
         * 13 12-word arguments plus the fixed header/path/env/fd map
         * exercise the large path; overflow and refusal never RUN. */
        {
                kword_t r[12], *records[DSH_MAX_ARGS];
                unsigned int before=calls, expected;
                r[0]=64U;
                for(i=1;i<12U;++i) r[i]=0;
                for(i=0;i<DSH_MAX_ARGS;++i) records[i]=r;
                expected=(unsigned int)dsh_build_run(0,0U,&state,path_record,13U,records,0,1,7U, SYS_RUN_PGRP_NEW,0);
                if(expected<=DSH_RUN_LOCAL_WORDS || expected>DSH_RUN_WORDS) return 18;
                /* Every smaller output capacity must return the exact
                 * size without writing beyond the supplied prefix. */
                for(i=0U;i<=expected;++i) {
                        for(j=0U;j<DSH_RUN_WORDS+2U;++j) block[j]=012345UL;
                        if(dsh_build_run(block+1,i,&state,path_record,13U,records,0,1,7U, SYS_RUN_PGRP_NEW,0)!=(int)expected || block[0]!=012345UL) return 23;
                        for(j=i+1U;j<DSH_RUN_WORDS+2U;++j) if(block[j]!=012345UL) return 24;
                }
                if(dsh_launch_path(&state,path_record,13U,records,0,1,SYS_RUN_PGRP_NEW,0,&pid) || calls!=before+1U || allocated || alloc_calls!=1U || free_calls!=1U || (captured[0]&0777777UL)!=expected) return 19;
                refuse=1U;
                if(dsh_launch_path(&state,path_record,13U,records,0,1,SYS_RUN_PGRP_NEW,0,&pid)!=DSH_ERROR || calls!=before+1U || allocated || alloc_calls!=2U || free_calls!=1U) return 20;
                refuse=0U;
                if(dsh_launch_path(&state,path_record,DSH_MAX_ARGS,records,0,1,SYS_RUN_PGRP_NEW,0,&pid)!=DSH_ERROR || calls!=before+1U || alloc_calls!=2U) return 21;
                run_result=-1;
                if(dsh_launch_path(&state,path_record,13U,records,0,1,SYS_RUN_PGRP_NEW,0,&pid)!=DSH_NOT_FOUND || allocated || free_calls!=2U || stat_calls!=1U) return 22;
                stat_calls=0U;
                /* Fill the complete existing 192-word contract exactly,
                 * then add another counted record. */
                {
                        kword_t tail[12];
                        unsigned int fixed, rest, argc;
                        fixed=(unsigned int)dsh_build_run(0,0U,&state,path_record,0U,records,0,1,7U, SYS_RUN_PGRP_NEW,0);
                        argc=(DSH_RUN_WORDS-fixed)/12U;
                        rest=(DSH_RUN_WORDS-fixed)%12U;
                        if(!rest) { --argc; rest=12U; }
                        if(argc>=DSH_MAX_ARGS || rest==0U) return 25;
                        for(i=0U;i<12U;++i) tail[i]=0;
                        tail[0]=(rest-1U)*6U;
                        if(tail[0]>64U) tail[0]=64U;
                        records[argc++]=tail;
                        run_result=23;
                        before=calls;
                        if(dsh_launch_path(&state,path_record,argc,records,0,1,SYS_RUN_PGRP_NEW,0,&pid) || calls!=before+1U || allocated || (captured[0]&0777777UL)!=DSH_RUN_WORDS) return 26;
                        records[argc++]=r;
                        if(dsh_launch_path(&state,path_record,argc,records,0,1,SYS_RUN_PGRP_NEW,0,&pid)!=DSH_ERROR || calls!=before+1U || allocated) return 27;
                }
        }
        run_result = -1;
        if (dsh_launch_path(&state,path_record,2U,short_args,0,1,1,0,&pid) != DSH_NOT_FOUND || stat_calls != 1) return 9;
        stat_result = 0;
        if (dsh_launch_path(&state,path_record,2U,short_args,0,1,1,0,&pid) != 126 || stat_calls != 2) return 10;
        make(&a,":/X:/Y/:");
        if (dsh_make_path(&out,a.words,0,0,&argv[0]) || !dsh_s6_eq_text(&out,"TRUE")) return 11;
        if (dsh_make_path(&out,a.words,1,3,&argv[0]) || !dsh_s6_eq_text(&out,"/X/TRUE")) return 12;
        if (dsh_make_path(&out,a.words,4,7,&argv[0]) || !dsh_s6_eq_text(&out,"/Y/TRUE")) return 13;
        /* Worker mode and descriptor mapping: verify every word of the
         * request against an independent reconstruction from text. */
        {
                kword_t cmd[DSH_REC_WORDS], expect[DSH_RUN_WORDS];
                unsigned int mode, argc, k, off, count;
                const char *args[4] = { "/SYSTEM/EXEC/DSH", "DSH", "-S", "ECHO HELLO" };
                run_result=23;
                make(&out,args[3]);
                if (dsh_s6_pack(&out,cmd,DSH_REC_WORDS)) return 28;
                for (mode=0U; mode<2U; ++mode) {
                        argc=mode ? 3U : 2U;
                        args[2]=mode ? "-S" : "-IR-V62";
                        off=SYS_RUN_FIXED_WORDS;
                        for(k=0U;k<=argc;++k) {
                                make(&out,args[k]);
                                count=1U+(out.len+5U)/6U;
                                if(dsh_s6_pack(&out,expect+off,count)) return 29;
                                off+=count;
                        }
                        make(&out,"PATH=/X:/Y/");
                        count=1U+(out.len+5U)/6U;
                        if(dsh_s6_pack(&out,expect+off,count)) return 30;
                        off+=count;
                        expect[off++]=SYS_RUN_FD_MAP(0,mode?0:7);
                        expect[off++]=SYS_RUN_FD_MAP(1,mode?8:1);
                        expect[off++]=SYS_RUN_FD_MAP(2,2);
                        expect[0]=SYS_RUN_HEADER(SYS_RUN_VERSION,off);
                        expect[1]=SYS_RUN_PGRP_NEW | (mode ? 0U : SYS_RUN_SCOPED);
                        expect[2]=0; expect[3]=3; expect[4]=argc; expect[5]=1;
                        if(dsh_launch_worker(&state,mode?cmd:0,mode?0:7,
                            mode?8:1,&pid) || pid!=23 || allocated) return 31;
                        for(k=0U;k<off;++k) if(captured[k]!=expect[k]) return 32;
                }
        }
        {
                /* EXEC shares only the counted path/argv/env stream, not
                 * the RUN descriptor maps or process-group header. */
                kword_t expect[DSH_RUN_WORDS], widearg[12], *records[13];
                unsigned int before = calls, n, k, f = free_calls;
                int built = dsh_build_run(expect, DSH_RUN_WORDS, &state,
                    path_record, 2U, short_args, 0, 1, 7U, SYS_RUN_PGRP_NEW, 0U);
                if (built < 0) return 33;
                n = (unsigned int)built - 6U;
                dsh_owned_fds = (1U << 3U) | (1U << 15U);
                stat_result = -1;
                if (dsh_launch_path(&state, path_record, 2U, short_args, 0, 1,
                    DSH_REPLACE, 0U, 0) != DSH_NOT_FOUND ||
                    exec_calls != 1U || calls != before || allocated ||
                    captured[0] != SYS_RUN_HEADER(SYS_EXEC_VERSION,n) ||
                    captured[1] != SYS_EXEC_ARGC(2U,dsh_owned_fds) ||
                    captured[2] != 1U) return 34;
                for (k=3U;k<n;++k) if (captured[k]!=expect[k+3U]) return 35;
                widearg[0]=64U;
                for (k=1U;k<12U;++k) widearg[k]=0;
                for (k=0U;k<13U;++k) records[k]=widearg;
                stat_result=0;
                if (dsh_launch_path(&state,path_record,13U,records,0,1,
                    DSH_REPLACE,0U,0)!=126 || exec_calls!=2U ||
                    calls!=before || allocated || free_calls!=f+1U ||
                    captured[1]!=SYS_EXEC_ARGC(13U,dsh_owned_fds)) return 36;
                dsh_owned_fds=0;
        }
        {
                unsigned int mask, k, n, off, before;
                kword_t expect[DSH_RUN_WORDS];
                run_result=23;
                for(mask=0;mask<8;++mask) {
                        present=mask;
                        before=presence_calls;
                        n=(unsigned int)dsh_build_run(expect,DSH_RUN_WORDS,&state,
                            path_record,2U,short_args,0,1,mask,SYS_RUN_PGRP_NEW,0U);
                        if(dsh_launch_path(&state,path_record,2U,short_args,0,1,
                            SYS_RUN_PGRP_NEW,0U,&pid)||presence_calls!=before+3U) return 37;
                        if(captured[0]!=SYS_RUN_HEADER(SYS_RUN_VERSION,n))return 38;
                        for(k=0;k<n;++k)if(captured[k]!=expect[k])return 39;
                        off=n-(unsigned int)captured[3];
                        for(k=0;k<3;++k)if(mask&(1U<<k))
                                if(captured[off++]!=SYS_RUN_FD_MAP(k,k))return 40;
                        if(off!=n)return 41;
                }
                present=7U;
        }
        {
                /* Exercise an entire synchronous search with changing
                 * prefix size, including a 48-word scratch transition,
                 * exact192 admission, overflow and terminal failures. */
                static const char *names[]={
                    "X","/ABCDEFGHIJKLMNO/X","/Y/X",
                    "/ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/X","X",
                    "/1234567890123456789012345678901234567890123456789012345678901/X"
                };
                
                kword_t expect[DSH_RUN_WORDS],longarg[12],*records[DSH_MAX_ARGS];
                unsigned int ac,m,mode,k,j,tests=0,oldpresence,oldalloc,oldfree,oldruns,oldexec,oldstat;
                int total,status,want,hit;
                longarg[0]=64U;
                for(k=1;k<12;++k) longarg[k]=0123456701234UL;
                for(k=0;k<DSH_MAX_ARGS;++k) records[k]=longarg;
                for(ac=1;ac<=16;++ac)
                    for(mode=0;mode<2;++mode)
                        for(m=0;m<8;++m) {
                                unsigned int launchmode=mode?DSH_REPLACE:SYS_RUN_PGRP_NEW;
                                present=m;run_result=-1;stat_result=-1;
                                for(j=0;j<sizeof(names)/sizeof(names[0]);++j) {
                                        if(set_path(names[j])) return 42;
                                        total=dsh_build_run(expect,DSH_RUN_WORDS,&state,path_record,
                                            ac,records,0,1,m,launchmode,0U);
                                        oldpresence=presence_calls;oldalloc=alloc_calls;
                                        oldfree=free_calls;oldruns=calls;oldexec=exec_calls;oldstat=stat_calls;
                                        hit=j==5;
                                        stat_result=hit?0:-1;
                                        want=total<0?DSH_ERROR:hit?126:DSH_NOT_FOUND;
                                        pid=-99;
                                        status=dsh_launch_request(&state,path_record,ac,records,
                                            0,1,launchmode,0U,&pid,0U);
                                        if(status!=want || pid!=-99) return 43;
                                        if(total>=0 && memcmp(captured,expect,total*sizeof(kword_t))) return 44;
                                        /* Current admission is synchronous and owns no
                                         * cached request after returning. */
                                        if(allocated ||
                                            presence_calls!=oldpresence+(mode?0U:3U) ||
                                            alloc_calls!=oldalloc+(total>(int)DSH_RUN_LOCAL_WORDS) ||
                                            free_calls!=oldfree+(total>(int)DSH_RUN_LOCAL_WORDS) ||
                                            calls!=oldruns+(total>=0 && !mode) ||
                                            exec_calls!=oldexec+(total>=0 && mode) ||
                                            stat_calls!=oldstat+(total>=0)) return 49;
                                        ++tests;
                                        if(status!=DSH_NOT_FOUND) break;
                                }
                                if(allocated) return 45;
                        }
                /* Explicit RUN success and forced growth refusal. */
                present=7U;run_result=-1;stat_result=-1;
                set_path("X");
                if(dsh_launch_request(&state,path_record,2U,short_args,0,1,
                    SYS_RUN_PGRP_NEW,0,&pid,0U)!=DSH_NOT_FOUND) return 46;
                run_result=23;set_path("/SYSTEM/EXEC/TRUE");
                if(dsh_launch_request(&state,path_record,2U,short_args,0,1,
                    SYS_RUN_PGRP_NEW,0,&pid,0U)||pid!=23) return 47;
                refuse=1;
                if(dsh_launch_request(&state,path_record,8U,records,0,1,
                    SYS_RUN_PGRP_NEW,0,&pid,0U)!=DSH_ERROR || allocated) return 48;
                refuse=0;
                printf("RUN/EXEC: %u path/FD/ABI comparisons, success/refusal PASS\n",tests);
        }
        /* Preserve the caller-owned argument-vector checks from the
         * retired direct-reuse experiment. The current synchronous
         * builder does not grow, trim or reuse the caller's storage. */
        {
                kword_t owned[DSH_RUN_WORDS+2U],saved[DSH_RUN_WORDS+2U];
                kword_t expect[DSH_RUN_WORDS],*records[DSH_MAX_ARGS];
                unsigned int ac,m,k,j,used,tests=0;
                int total,status;
                if(set_path("/SYSTEM/EXEC/TRUE")) return 50;
                for(ac=3;ac<=15;++ac) {
                        for(j=0;j<DSH_RUN_WORDS+2U;++j)
                                owned[j]=012345UL;
                        used=1U;
                        for(k=0;k<ac;++k) {
                                records[k]=owned+used;
                                owned[used++]=64U;
                                for(j=0;j<11U;++j)
                                        owned[used++]=(kword_t)(k*17U+j+1U);
                        }
                        memcpy(saved,owned,sizeof(owned));
                        for(m=0;m<8;++m) {
                                present=m;
                                total=dsh_build_run(expect,DSH_RUN_WORDS,&state,
                                    path_record,ac,records,0,1,m,SYS_RUN_PGRP_NEW,0);
                                for(k=0;k<2;++k) {
                                        run_result=k?-1:23;
                                        stat_result=-1;
                                        pid=-99;
                                        status=dsh_launch_path(&state,path_record,
                                            ac,records,0,1,SYS_RUN_PGRP_NEW,0,&pid);
                                        if(status!=(total<0?DSH_ERROR:k?DSH_NOT_FOUND:0) ||
                                            pid!=(total>=0 && !k?23:-99)) return 51;
                                        if(total>=0 && memcmp(captured,expect,
                                            (unsigned int)total*sizeof(kword_t))) return 52;
                                        if(allocated || memcmp(owned,saved,sizeof(owned)))
                                                return 53;
                                        for(j=0;j<ac;++j)
                                                if(records[j]!=owned+1U+j*12U)
                                                        return 54;
                                        ++tests;
                                }
                        }
                }
                present=7U;
                printf("Caller-owned arguments: %u success/refusal and guard checks PASS\n",
                    tests);
        }
        printf("DSH packed RUN/EXEC: %u accepted length pairs, all 4225 checked; request and path PASS\n", cases);
        return 0;
}
