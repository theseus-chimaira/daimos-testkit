/* A true entry proof may move the test to the bottom.  False or
 * unknown proofs must retain the initial test, including side effects.
 */
static int clear(int *p) { *p=0; return 0; }
static int calls;
static int check(void) { ++calls; return 0; }

static int plain(void)
{
    int i, sum=0;
    for(i=1;i<5;++i) sum+=i;
    return sum;
}
static int unsigned_entry(void)
{
    unsigned i;
    for(i=0777777777777U;i>0U;--i) return 1;
    return 0;
}
static int signed_entry(void)
{
    int i;
    for(i=-2;i<0;++i) return 1;
    return 0;
}
static int overwritten(void)
{
    int i;
    for(i=1,i=0;i!=0;++i) return 1;
    return 0;
}
static int alias_entry(void)
{
    int i;
    for(i=1,clear(&i);i!=0;++i) return 1;
    return 0;
}
static int wide_entry(void)
{
    long long i;
    for(i=34359738368LL;i==0;++i) return 1;
    return 0;
}
static int volatile_entry(void)
{
    volatile int i;
    for(i=1;i>0;--i) return i;
    return 0;
}
static int short_entry(void)
{
    int i;
    for(i=0;i!=0 && 1/i>0;++i) return 1;
    return 0;
}
static int call_entry(void)
{
    int i;
    for(i=0;check();++i) return 1;
    return 0;
}
static int unsigned_wrap(void)
{
    unsigned i;
    for(i=0777777777777U;i+1U==0U;--i) return 1;
    return 0;
}
static int short_or(void)
{
    int i;
    for(i=1;i>0 || check();++i) return 1;
    return 0;
}
int main(void)
{
    if(plain()!=10 || unsigned_entry()!=1 || signed_entry()!=1) return 1;
    if(overwritten() || alias_entry() || wide_entry()) return 2;
    if(volatile_entry()!=1 || short_entry() || call_entry() || calls!=1) return 3;
    if(unsigned_wrap()!=1 || short_or()!=1 || calls!=1) return 4;
    return 0;
}
