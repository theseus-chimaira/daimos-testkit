/* Exercise the actual profile gates and V140 snapshot encoder. */
#include <assert.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "dsh_exec.c"
#include "dsh_interactive.h"
/* Only the frozen V202 sender needs this historical copy-out mock. */
static int reference_var_copy(const struct dsh_state *,unsigned int,
    struct dsh_s6 *,struct dsh_s6 *);
#include "daimos-dsh-snapshot-reference.h"

static unsigned int lookups;
static char prompt_text[8];
int u_puts(int fd, const char *s)
{
        assert(fd == 1 && strlen(s) < sizeof(prompt_text));
        strcpy(prompt_text, s);
        return 0;
}
static int reference_var_copy(const struct dsh_state *st, unsigned int slot,
    struct dsh_s6 *name, struct dsh_s6 *value)
{
        const struct dsh_var *v=&st->vars[slot];
        unsigned int i,n;
        ++lookups;
        if(!v->meta || (v->meta&DSH_VAR_HIDDEN)) return 0;
        memset(name,0,sizeof(*name)); memset(value,0,sizeof(*value));
        name->len=(v->meta>>DSH_VAR_NAME_SHIFT)&DSH_VAR_LENGTH_MASK;
        value->len=(v->meta>>DSH_VAR_VALUE_SHIFT)&DSH_VAR_LENGTH_MASK;
        n=(name->len+5U)/6U;
        for(i=0U;i<n;++i) name->words[i]=v->payload[i];
        for(i=0U;i<(value->len+5U)/6U;++i) value->words[i]=v->payload[n+i];
        return (v->meta&DSH_VAR_EXPORTED)?2:1;
}

#define GUARD 012345670123UL
union dsh_transient dsh_transient;
static kword_t wide[194], captured[192];
static unsigned int allocated,allocs,frees,runs,refuse,mask=7U,probes;
static int run_result=23;
kword_t *dsh_heap_alloc(unsigned int n)
{
        ++allocs;
        if(refuse) return 0;
        assert(!allocated && n<=192U);
        allocated=n; wide[0]=wide[n+1]=GUARD;
        return wide+1;
}
void dsh_heap_free(kword_t *p)
{
        assert(p==wide+1 && allocated && wide[0]==GUARD &&
            wide[allocated+1]==GUARD);
        allocated=0; ++frees;
}
int dsys_dup2(int fd,int dst)
{
        assert(fd==dst && fd>=0 && fd<3);
        ++probes;
        return (mask&(1U<<fd))?fd:-1;
}
/* This fixture exercises worker RUN, never path lookup or EXEC. */
int dsys_exec(struct sys_exec_args *req)
{
        (void)req;
        abort();
}
int dsys_stat(kword_t *path, struct vfs_stat *st)
{
        (void)path;
        (void)st;
        abort();
}
int dsys_run(struct sys_run *r)
{
        unsigned int n=r->version_words&0777777UL;
        assert(n<=192U);
        if(n<=DSH_RUN_LOCAL_WORDS)
                assert((kword_t *)r==dsh_run_block && !allocated);
        else assert((kword_t *)r==wide+1 && n==allocated);
        memcpy(captured,r,n*sizeof(kword_t));
        ++runs; return run_result;
}

/* Match both production stages against the frozen complete sender. */
static int snapshot_state(struct dsh_pipe_writer *w,struct dsh_state *st,
    unsigned int sections)
{
#if DSH_MINIMAL_PROFILE
        return dsh_pipe_snapshot(w,st,sections);
#else
        assert(sections==DSH_SNAP_ALL);
        return dsh_pipe_snapshot(w,st);
#endif
}

static void snapshot_body(struct dsh_state *st,const kword_t *body,
    unsigned int body_words)
{
        kword_t words[192];
        struct dsh_pipe_writer w={words,14,192,192,0,0};
#if DSH_MINIMAL_PROFILE
        (void)st;
        assert(dsh_pipe_payload(&w,0U,0,body,body_words)!=0);
        assert(w.used==14 && !w.chunks);
#else
        kword_t ref[192];
        struct ref_pipe_writer r={ref,14U,0U,192U};
        unsigned int used;
        assert(!ref_pipe_snapshot(&r,st,0U,0,DSH_SNAP_ALL,body,body_words));
        used=r.base+r.count+(r.count+16U)/17U;
        assert(!snapshot_state(&w,st,DSH_SNAP_ALL));
        assert(!dsh_pipe_payload(&w,0U,0,body,body_words));
        assert((unsigned int)w.used==used &&
            (unsigned int)w.chunks==(r.count+16U)/17U);
        assert(!memcmp(words+14U,ref+14U,(used-14U)*sizeof(kword_t)));
#endif
}

static unsigned int snapshot(struct dsh_state *st, int id,
    kword_t **argv, unsigned int sections)
{
        kword_t words[192],ref[192];
        struct dsh_pipe_writer w={words,14,192,192,0,0};
        struct ref_pipe_writer r={ref,14U,0U,192U};
        unsigned int used,i,cap,maps,oldruns,oldallocs,oldfrees,oldprobes;
        int pid;
        assert(dsh_snapshot_sections(id)==sections);
        lookups=0;
        assert(!ref_pipe_snapshot(&r,st,1U,argv,sections,0,0U));
        assert(lookups==((sections&DSH_SNAP_VAR)?DSH_MAX_VARS:0U));
        used=r.base+r.count+(r.count+16U)/17U;
        lookups=0;
        assert(!snapshot_state(&w,st,sections));
        assert(!dsh_pipe_payload(&w,1U,argv,0,0U));
        if (lookups || (unsigned int)w.used!=used ||
            (unsigned int)w.chunks!=(r.count+16U)/17U) {
                unsigned int j;
                fprintf(stderr,"snapshot sections=%u current=%d ref=%u chunks=%d/%u\n",
                    sections,w.used,used,w.chunks,(r.count+16U)/17U);
                for (j=14U;j<(unsigned int)w.used && j<used;++j)
                        fprintf(stderr,"%u: %lo / %lo\n",j,
                            (unsigned long)words[j],(unsigned long)ref[j]);
        }
        assert(!lookups && (unsigned int)w.used==used &&
            (unsigned int)w.chunks==(r.count+16U)/17U);
        assert(!memcmp(words+14U,ref+14U,(used-14U)*sizeof(kword_t)));
        for(cap=0U;cap<=used;++cap) {
                for(i=0U;i<192U;++i) words[i]=GUARD;
                w.block=words;w.used=14;w.limit=192;w.capacity=(int)cap;
                w.chunks=w.left=0;
                assert(!snapshot_state(&w,st,sections));
                assert(!dsh_pipe_payload(&w,1U,argv,0,0U));
                assert((unsigned int)w.used==used);
                for(i=cap;i<192U;++i) assert(words[i]==GUARD);
                for(i=14U;i+1U<cap && i<used;i+=18U) {
                        unsigned int n=ref[i]/6U;
                        if(n>cap-i-1U) n=cap-i-1U;
                        assert(words[i]==n*6U);
                        assert(!memcmp(words+i+1U,ref+i+1U,n*sizeof(kword_t)));
                }
        }
        /* Exercise actual launch scratch/exact allocation and all FD masks. */
        for(mask=0U;mask<8U;++mask) {
                oldruns=runs;oldallocs=allocs;oldfrees=frees;oldprobes=probes;
                maps=(mask&1U)+((mask>>1U)&1U)+(mask>>2U);
                assert(!dsh_launch_pipeline_worker(st,1U,argv,SYS_RUN_PGRP_NEW,
                    0U,&pid,id,0,0U));
                assert(pid==23 && runs==oldruns+1U && probes==oldprobes+3U);
                assert((captured[0]&0777777UL)==used+maps && captured[3]==maps);
                assert(!memcmp(captured+14U,ref+14U,(used-14U)*sizeof(kword_t)));
                {
                        /* The previous worker-launch fixture checked the
                         * whole wire prefix and footer, not just payload. */
                        static const kword_t prefix[]={020UL,0176371636445UL,
                            0551745704543UL,0174463500000UL,3UL,0446350000000UL,
                            5UL,0156021242000UL};
                        unsigned int n=used,fd;
                        assert(captured[0]==SYS_RUN_HEADER(SYS_RUN_VERSION,used+maps));
                        assert(captured[1]==SYS_RUN_PGRP_NEW && !captured[2] &&
                            captured[4]==(r.count+16U)/17U+2U && !captured[5]);
                        assert(!memcmp(captured+6,prefix,sizeof(prefix)));
                        for(fd=0;fd<3;++fd) if(mask&(1U<<fd))
                                assert(captured[n++]==SYS_RUN_FD_MAP(fd,fd));
                        assert(n==used+maps);
                }
                assert(!allocated && allocs==oldallocs+(used+maps>DSH_RUN_LOCAL_WORDS));
                assert(frees==oldfrees+(used+maps>DSH_RUN_LOCAL_WORDS));
                /* A failed RUN must not publish a child or retain an
                 * exact-sized packet allocation. */
                run_result=-1;
                pid=-123;
                assert(dsh_launch_pipeline_worker(st,1U,argv,SYS_RUN_PGRP_NEW,
                    0U,&pid,id,0,0U)==DSH_ERROR);
                assert(pid==-123 && !allocated && runs==oldruns+2U);
                assert(allocs==oldallocs+2U*(used+maps>DSH_RUN_LOCAL_WORDS));
                assert(frees==oldfrees+2U*(used+maps>DSH_RUN_LOCAL_WORDS));
                assert(probes==oldprobes+6U);
                run_result=23;
                if(used+maps>DSH_RUN_LOCAL_WORDS) {
                        refuse=1U;
                        assert(dsh_launch_pipeline_worker(st,1U,argv,SYS_RUN_PGRP_NEW,
                            0U,&pid,id,0,0U)==DSH_ERROR);
                        assert(!allocated && runs==oldruns+2U && pid==-123);
                        refuse=0U;
                }
        }
        mask=7U;
        return r.count;
}
/* Compare the complete hard-limit range, including the last word
 * before a new chunk header. Failed writes must not advance state. */
static void writer_bounds(void)
{
        kword_t out[194],ref[194];
        unsigned int limit,i;
        for(limit=14U;limit<=192U;++limit) {
                struct dsh_pipe_writer w={out+1,14,(int)limit,(int)limit,0,0};
                struct ref_pipe_writer r={ref+1,14U,0U,limit};
                int a,b;
                for(i=0U;i<194U;++i) out[i]=ref[i]=GUARD;
                for(i=0U;i<192U;++i) {
                        a=dsh_pipe_put(&w,GUARD+i+1U);
                        b=ref_pipe_put(&r,GUARD+i+1U);
                        assert(a==b);
                        assert((unsigned int)w.used==r.base+r.count+(r.count+16U)/17U);
                        if(a) break;
                }
                assert(i<192U && !memcmp(out,ref,sizeof(out)));
                assert(out[0]==GUARD && out[193]==GUARD);
        }
}

/* The span encoder returns a one-past source cursor, including for
 * zero words. Hard-limit refusal returns null and preserves the exact
 * prefix already admitted by the reference writer. */
static void word_cursor_bounds(void)
{
        kword_t source[192],out[194],ref[194];
        unsigned int i,n,limit;
        for(i=0U;i<192U;++i) source[i]=GUARD+i+1U;
        for(limit=14U;limit<=192U;++limit) for(n=0U;n<=192U;++n) {
                struct dsh_pipe_writer w={out+1,14,(int)limit,(int)limit,0,0};
                struct ref_pipe_writer r={ref+1,14U,0U,limit};
                const kword_t *end;
                for(i=0U;i<194U;++i) out[i]=ref[i]=GUARD;
                end=dsh_pipe_words(&w,source,(int)n);
                for(i=0U;i<n;++i)
                        if(ref_pipe_put(&r,source[i])) break;
                assert(end==(i==n?source+n:0));
                assert((unsigned int)w.used==r.base+r.count+(r.count+16U)/17U);
                assert(!memcmp(out,ref,sizeof(out)));
        }
}

/* Reuse the snapshot fixture to exercise the shared bounded
 * counted vector reader, including every truncation boundary. */
static void vector_bounds(void)
{
        kword_t block[14]={0},*args[2];
        const kword_t *p;
        unsigned int n,cap;
        for(n=0U;n<=64U;++n) {
                unsigned int words=1U+(n+5U)/6U;
                block[0]=n;
                block[words]=0;
                for(cap=0U;cap<=words+1U;++cap) {
                        p=block;
                        args[0]=args[1]=0;
                        if(cap==words+1U) {
                                assert(!dsh_pipe_vector(&p,block+cap,args,2));
                                assert(args[0]==block && args[1]==block+words &&
                                    p==block+cap);
                        } else
                                assert(dsh_pipe_vector(&p,block+cap,args,2));
                }
        }
        block[0]=65;
        p=block;
        assert(dsh_pipe_vector(&p,block+14,args,1) && p==block);
}

/* The startup area is a single writable array, just as in
 * vm_space_startup. Reuse the existing packet fixture, comparing
 * every complete length and malformed chunk against a separate copy. */
static void unpack_bounds(void)
{
        kword_t data[220],expected[192],saved[220],*argv[24];
        unsigned int words,i,j,off,n,argc,left;
        for(words=1;words<=192U;++words) {
                for(i=0;i<220U;++i) data[i]=GUARD;
                off=3;argc=2;left=words;
                for(i=0;i<words;++i) expected[i]=GUARD+i+1U;
                i=0;
                while(left) {
                        n=left>17U?17U:left;
                        argv[argc++]=data+off;
                        data[off++]=n*6U;
                        for(j=0;j<n;++j) data[off++]=expected[i++];
                        left-=n;
                }
                memcpy(saved,data,sizeof(data));
                assert(dsh_pipe_unpack((int)argc,argv)==words);
                assert(!memcmp(data+3,expected,words*sizeof(kword_t)));
                assert(!memcmp(data,saved,3*sizeof(kword_t)));
                assert(!memcmp(data+3+words,saved+3+words,
                    (220U-3U-words)*sizeof(kword_t)));
                /* Bad final length must leave even earlier chunks intact. */
                memcpy(data,saved,sizeof(data));
                *argv[argc-1]=103U;
                memcpy(saved,data,sizeof(data));
                assert(!dsh_pipe_unpack((int)argc,argv));
                assert(!memcmp(data,saved,sizeof(data)));
        }
        /* Reject wrong count, partial nonfinal chunks, noncontiguous
         * argument pointers, nonintegral native word counts. */
        argv[2]=data+3;argv[3]=data+21;
        data[3]=102U;data[21]=6U;
        assert(!dsh_pipe_unpack(2,argv));
        assert(!dsh_pipe_unpack(25,argv));
        argv[3]=data+22;
        assert(!dsh_pipe_unpack(4,argv));
        argv[3]=data+21;data[3]=96U;
        assert(!dsh_pipe_unpack(4,argv));
        data[3]=7U;
        assert(!dsh_pipe_unpack(3,argv));
        data[3]=0U;
        assert(!dsh_pipe_unpack(3,argv));
        /* Full 204-word transport is not admitted under 192 bound. */
        for(i=0;i<12U;++i) {
                argv[2+i]=data+3+18*i;
                *argv[2+i]=102U;
        }
        assert(!dsh_pipe_unpack(14,argv));
}

static int pack_text(struct dsh_s6 *dst, const char *text)
{
        memset(dst,0,sizeof(*dst));
        while (*text)
                if (dsh_s6_append(dst,*text++)) return -1;
        return 0;
}

static int lex(const char *text)
{
        struct dsh_line line;
        kword_t data[PF63_RECORD_WORDS];
        unsigned int i, pos=0;
        int rc;
        dsh_line_clear(&line);
        for (i = 0U; text[i]; ++i)
                line.words[i/6U] |= (kword_t)(text[i]-040) << (30U-6U*(i%6U));
        line.len = i;
        while ((rc=dsh_lex_next(&line,&pos,data))>0) {}
        return rc;
}
int main(void)
{
        struct dsh_state st = {0};
        kword_t alias[DSH_ALIAS_PAIR_WORDS];
        struct dsh_s6 alias_name={0},alias_value={0};
        kword_t body[5],payload[22];
        struct dsh_s6 vn,vv;
        unsigned int i,nl,vl,nw;
        struct dsh_s6 pos, command, fname;
        kword_t *argv[1];
        unsigned int all, empty;
        /* Hosted fixed strings have padding between len and words.
         * The native record casts in this test require it to be zero. */
        memset(&st,0,sizeof(st));
        memset(&pos,0,sizeof(pos)); memset(&command,0,sizeof(command));
        memset(&fname,0,sizeof(fname));
        memset(&alias_name,0,sizeof(alias_name)); memset(&alias_value,0,sizeof(alias_value));
        assert(!pack_text(&st.identity, "DSH"));
        assert(!pack_text(&pos, "P"));
        assert(!pack_text(&command, "SET"));
        assert(!pack_text(&alias_name, "A"));
        assert(!pack_text(&alias_value, "B"));
        assert(!pack_text(&fname, "F"));
        dsh_alias_store(alias,(const kword_t *)&alias_name,(const kword_t *)&alias_value);
        assert(alias[0]==1UL && dsh_alias_value(alias)==alias+2U);
        assert(dsh_s6_equal_record(&alias_name,alias));
        assert(dsh_s6_equal_record(&alias_value,alias+2U));
        assert(!pack_text(&vn,"X"));
        assert(!pack_text(&vv,"VALUE"));
        payload[0]=vn.words[0];payload[1]=vv.words[0];
        st.vars[0].meta=DSH_VAR_EXPORTED|(1UL<<DSH_VAR_NAME_SHIFT)|
            (5UL<<DSH_VAR_VALUE_SHIFT);
        st.vars[0].payload=payload;
        { static kword_t *posargs[1]; posargs[0]=(kword_t *)&pos; st.counted_args=posargs; }
        st.argc = 1U; st.aliases[0] = alias;
        argv[0] = (kword_t *)&command;
        assert(dsh_record_copy(argv[0], body) == 2U);
        body[0] |= (kword_t)DSH_T_WORD<<DSH_RECORD_TYPE_SHIFT;
        body[2] = DSH_N_SIMPLE | (3UL<<5U) | (1UL<<15U) | (1UL<<20U);
        assert(!pf62_validate(body, 3U));
        assert(dsh_record_copy((const kword_t *)&fname, body+3U) == 2U);
        dsh_functions[0].name = body+3U;
        snapshot_body(&st,body,3U);
        all = snapshot(&st, DSH_BI_NONE, argv, DSH_SNAP_ALL);
        assert(snapshot(&st, DSH_BI_SOURCE, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_TRAP, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_EXEC, argv, DSH_SNAP_ALL) == all);
        assert(snapshot(&st, DSH_BI_WHENCE, argv, DSH_SNAP_ALL) == all);
#if DSH_MINIMAL_PROFILE
        empty = snapshot(&st, DSH_BI_CD, argv, 0U);
        assert(snapshot(&st, DSH_BI_UMASK, argv, 0U) == empty);
        assert(snapshot(&st, DSH_BI_EXIT, argv, 0U) == empty);

        assert(snapshot(&st, DSH_BI_READ, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_UNSET, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_EXPORT, argv, DSH_SNAP_VAR) == empty+5U);
        assert(snapshot(&st, DSH_BI_SHIFT, argv, DSH_SNAP_POS) == empty+2U);
        assert(snapshot(&st, DSH_BI_GETOPTS, argv, DSH_SNAP_VAR|DSH_SNAP_POS) == empty+7U);
        assert(snapshot(&st, DSH_BI_ALIAS, argv, DSH_SNAP_ALIAS) == empty+4U);
        assert(snapshot(&st, DSH_BI_UNALIAS, argv, DSH_SNAP_ALIAS) == empty+4U);
        assert(all == empty+17U);
        assert(lex("CAT << ENDH") == DSH_E_SYNTAX);
        dsh_put_prompt(&st, 0U); assert(!strcmp(prompt_text, "# "));
        dsh_put_prompt(&st, 1U); assert(!strcmp(prompt_text, "> "));
#else
        empty = all;
        assert(snapshot(&st, DSH_BI_CD, argv, DSH_SNAP_ALL) == empty);

        assert(snapshot(&st, DSH_BI_GETOPTS, argv, DSH_SNAP_ALL) == empty);
        assert(!lex("CAT << ENDH"));
#endif
        assert(!lex("CAT < FILE ! SORT &"));
        assert(!lex("ECHO '<<'"));
        /* Full-length, empty, local and hidden payloads, chunk crossings. */
        for(nl=1U;nl<=64U;nl+=7U) for(vl=0U;vl<=64U;vl+=8U) {
                nw=(nl+5U)/6U;
                for(i=0U;i<22U;++i) payload[i]=012345670123UL;
                /* Canonical zero padding is part of the variable ABI. */
                if(nl%6U) payload[nw-1U]&=0777777777777UL<<((6U-nl%6U)*6U);
                if(vl%6U) payload[nw+(vl+5U)/6U-1U]&=0777777777777UL<<((6U-vl%6U)*6U);
                st.vars[0].meta=((kword_t)nl<<DSH_VAR_NAME_SHIFT)|
                    ((kword_t)vl<<DSH_VAR_VALUE_SHIFT)|DSH_VAR_LOCAL;
                st.vars[63].meta=st.vars[0].meta|DSH_VAR_HIDDEN;
                st.vars[63].payload=payload;
                snapshot(&st,DSH_BI_NONE,argv,DSH_SNAP_ALL);
                st.vars[0].meta|=DSH_VAR_EXPORTED;
                snapshot(&st,DSH_BI_NONE,argv,DSH_SNAP_ALL);
        }
        /* Full state cannot bypass the 192-word atomic RUN admission. */
        for(i=0U;i<DSH_MAX_VARS;++i) {
                st.vars[i].meta=(64UL<<DSH_VAR_NAME_SHIFT)|(64UL<<DSH_VAR_VALUE_SHIFT);
                st.vars[i].payload=payload;
        }
        {
                unsigned int oldruns=runs,oldallocs=allocs;
                int pid=-1;
                assert(dsh_launch_pipeline_worker(&st,1U,argv,SYS_RUN_PGRP_NEW,
                    0U,&pid,DSH_BI_NONE,0,0U)==DSH_ERROR);
                assert(runs==oldruns && allocs==oldallocs && pid==-1 && !allocated);
        }
        writer_bounds();
        word_cursor_bounds();
        vector_bounds();
        unpack_bounds();
        printf("DSH profile %d: snapshot %u/%u words PASS\n", DSH_MINIMAL_PROFILE, empty, all);
        return 0;
}
