/* Matched native workloads: full patterns and component ranges.
 * Common setup and correctness checks are counted in both binaries. */
#include "dsh.h"
#ifdef OLD_MATCH
extern int bench_match(const struct dsh_s6 *, const struct dsh_s6 *,
    const struct dsh_mask *);
#else
extern int bench_match(const struct dsh_s6 *, const struct dsh_s6 *,
    const struct dsh_mask *, int, int);
#endif
kword_t __test_exit;
static struct dsh_s6 value, pattern, part;
static struct dsh_mask quotes, part_quotes;
static const char *const values[]={"ABCDEFGH","ABCD","ABCXDEF","AAAAB", "A*B", "A?B", "", "ABCDEFG"};
static const char *const patterns[]={"A*H","A?CD","A*D?F","*A*B", "A*B", "A?B", "***", "A*X"};
static const int expected[]={1,1,1,1,1,1,1,0};
static void pack(struct dsh_s6 *s,const char *p)
{
        dsh_s6_clear(s);
        while(*p)dsh_s6_append(s,*p++);
}
int main(void)
{
        int i,j,k,first,last;
        for(i=0;i<8;++i) {
                pack(&value,values[i]);
                for(k=0;k<2;++k) {
                        dsh_s6_clear(&pattern);
                        dsh_mask_clear(&quotes);
                        first=k?31:0;
                        for(j=0;j<first;++j)dsh_s6_append(&pattern,'Z');
                        for(j=0;patterns[i][j];++j)
                                dsh_s6_append(&pattern,patterns[i][j]);
                        last=(int)pattern.len;
                        if(i==4 || i==5)dsh_mask_set(&quotes,first+1);
                        if(k)dsh_s6_append(&pattern,'X');
                        /* One component is reused for many directory names.
                         * Build the same reference slice in BOTH fixtures;
                         * no per-entry copying is charged to the old code. */
                        dsh_s6_clear(&part);
                        dsh_mask_clear(&part_quotes);
                        for(j=first;j<last;++j) {
                                dsh_s6_append(&part,dsh_s6_get(&pattern,j));
                                if(dsh_mask_test(&quotes,j))
                                        dsh_mask_set(&part_quotes,j-first);
                        }
                        for(j=0;j<12;++j) {
#ifdef OLD_MATCH
                                if(bench_match(&value,&part,&part_quotes)!=expected[i])return 1;
#else
                                if(bench_match(&value,&pattern,&quotes,first,last)!=expected[i])return 1;
#endif
                        }
                }
        }
        return 0;
}
