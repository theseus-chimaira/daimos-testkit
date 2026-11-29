/* Capture each variably modified declaration before its initializer.
** A subsequent change of the source bound must not change its stride. */
static int calls;
static int lim=3;
static int bound(void) { ++calls; return lim; }
static int plain(void)
{
    int a[2][3];
    int (*p)[bound()] = a;
    a[1][2]=23;
    if(calls!=1) return 1;
    lim=2;
    if(sizeof(*p)!=12) return 2;
    if(p[1][2]!=23 || calls!=1) return 3;
    return 0;
}
static int noinit(void)
{
    int a[2][3];
    int (*p)[bound()];
    if(calls!=2) return 4;
    p=a;
    lim=1;
    a[1][1]=29;
    if(sizeof(*p)!=12 || p[1][1]!=29 || calls!=2) return 5;
    return 0;
}
static int repeated(void)
{
    int i, a[2][3];
    for(i=0;i<3;++i) {
        int (*p)[bound()] = a;
        a[1][1]=31;
        if(p[1][1]!=31 || sizeof(*p)!=12) return 6;
    }
    if(calls!=5) return 7;
    return 0;
}
static int shared(void)
{
    int a[2][3];
    typedef int row[bound()];
    row *p=a, *q=a+1;
    lim=1;
    a[1][0]=42;
    if(sizeof(*p)!=12 || (*q)[0]!=42 || calls!=6) return 8;
    return 0;
}
static int statica[2][3];
static int staticptr(void)
{
    static int (*p)[bound()] = statica;
    if(sizeof(*p)!=12) return 9;
    lim=1;
    statica[1][2]=57;
    if(p[1][2]!=57 || sizeof(*p)!=12) return 10;
    return 0;
}
int main(void)
{
    int r;
    if((r=plain())!=0) return r;
    lim=3;
    if((r=noinit())!=0) return r;
    lim=3;
    if((r=repeated())!=0) return r;
    if((r=shared())!=0) return r;
    lim=3;
    if((r=staticptr())!=0 || calls!=7) return r ? r : 11;
    lim=3;
    if((r=staticptr())!=0 || calls!=8) return r ? r : 12;
    return 0;
}
