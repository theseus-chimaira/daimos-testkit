#include "dsh.h"
#include "syscall.h"
extern int dsh_append_env_record_v65(kword_t *,unsigned int,
    unsigned int *,const struct dsh_var *);
kword_t __test_exit;
static kword_t block[194],payload[22];
static struct dsh_s6 a,b;
static struct dsh_var v;

extern int dsh_append_record_v65(kword_t *,unsigned int,
    unsigned int *,const kword_t *);
extern int dsh_append_path_v65(kword_t *,unsigned int,
    unsigned int *,const struct dsh_s6 *);

/* Both entry points must copy an exact native record, or count without
 * writes. Test every length and every short capacity, guard both sides. */
static int test_records(void)
{
        unsigned int len,n,used,i,j,cap;
        kword_t record[12];
        int rc;
        for(len=0;len<=66U;++len) {
                record[0]=len;
                n=1U+(len+5U)/6U;
                for(i=1;i<n;++i)record[i]=012345670123UL+i;
                for(cap=0;cap<=n;++cap) {
                        for(j=0;j<194U;++j)block[j]=076543UL;
                        used=0;
                        rc=dsh_append_record_v65(block+1,cap,&used,record);
                        if(rc || used!=n)return 10;
                        if(block[0]!=076543UL)return 11;
                        for(j=0;j<193U;++j)
                                if(block[j+1U] !=
                                    ((cap==n && j<n)?record[j]:076543UL))return 12;
                }
                used=193U-n;
                if(dsh_append_record_v65(block,192U,&used,record)!=-1 ||
                    used!=193U-n)return 13;
                a.len=len;
                for(i=1;i<n;++i)a.words[i-1U]=record[i];
                used=192U-n;
                block[0]=block[193]=076543UL;
                if(dsh_append_path_v65(block+1,192U,&used,&a) ||
                    used!=192U || block[0]!=076543UL || block[193]!=076543UL)
                        return 14;
                for(i=0;i<n;++i)if(block[193U-n+i]!=record[i])return 15;
        }
        record[0]=67U;used=0;
        if(dsh_append_record_v65(block,192U,&used,record)!=-1 || used)return 16;
        record[0]=1UL<<35U;
        if(dsh_append_record_v65(block,192U,&used,record)!=-1 || used)return 17;
        return 0;
}

int main(void)
{
        unsigned int nl,vl,i,j,n,used,len,k,cap;
        int ch,rc;
        for(nl=0;nl<=64U;++nl)for(vl=0;vl<=64U;++vl) {
#ifdef DSH_ENV_CURATED
                if((nl>7U && nl<61U && nl!=37U) ||
                    (vl>7U && vl<61U && vl!=37U))continue;
#endif
                dsh_s6_clear(&a);dsh_s6_clear(&b);
                for(i=0;i<nl;++i)
                        (void)dsh_s6_append(&a,040+(int)((i*13U+nl)&63U));
                for(i=0;i<vl;++i)
                        (void)dsh_s6_append(&b,040+(int)((i*17U+vl)&63U));
                j=0;
                for(i=0;i<(nl+5U)/6U;++i)payload[j++]=a.words[i];
                for(i=0;i<(vl+5U)/6U;++i)payload[j++]=b.words[i];
                v.meta=DSH_VAR_EXPORTED|((kword_t)nl<<DSH_VAR_NAME_SHIFT)|
                    ((kword_t)vl<<DSH_VAR_VALUE_SHIFT)|(kword_t)payload;
                len=nl+1U+vl;n=1U+(len+5U)/6U;
                used=192U-n;
                for(i=0;i<194U;++i)block[i]=012345UL;
                rc=dsh_append_env_record_v65(block+1,192U,&used,&v);
                if(len>102U) {
                        if(rc!=-1 || used!=192U-n)return 1;
                        continue;
                }
                if(rc || used!=192U || block[193]!=012345UL ||
                    block[192U-n]!=012345UL || block[193U-n]!=len)return 2;
                for(i=0;i<(n-1U)*6U;++i) {
                        if(i<nl)ch=dsh_s6_get(&a,i);
                        else if(i==nl)ch='=';
                        else if(i<len)ch=dsh_s6_get(&b,i-nl-1U);
                        else ch=040;
                        if(((block[194U-n+i/6U]>>(30U-6U*(i%6U)))&077UL)
                            !=(kword_t)(ch-040))return 3;
                }
                used=193U-n;
                if(dsh_append_env_record_v65(block+1,192U,&used,&v)!=-1 ||
                    used!=193U-n)return 4;
                /* Count-only mode must never touch even the first word.
                 * Check every capacity for representative boundary pairs. */
                if((nl%6U)==0U && (vl%6U)==0U) {
                        for(cap=0;cap<n;++cap) {
                                for(k=0;k<194U;++k)block[k]=012345UL;
                                used=0;
                                if(dsh_append_env_record_v65(block+1,cap,&used,&v) ||
                                    used!=n)return 5;
                                for(k=0;k<194U;++k)if(block[k]!=012345UL)return 6;
                        }
                }
        }
        /* Corrupt metadata: null payload and out-of-range lengths. */
        for(i=0;i<3U;++i) {
                v.meta=i==0U?0UL:((kword_t)65U<<(i==1U?
                    DSH_VAR_NAME_SHIFT:DSH_VAR_VALUE_SHIFT))|(kword_t)payload;
                used=0;
                if(dsh_append_env_record_v65(block,192U,&used,&v)!=-1 || used)return 7;
        }
        return test_records();
}
