/* Entry labels in discarded-looking arms and unreachable suffixes
 * must remain valid in both optimized and unoptimized builds. */
static int branch(int x)
{
    if (x) goto L;
    if (1) return 1;
    else L: x+=2;
    return x+4;
}
static int suffix(int x)
{
    if (x) goto L;
    return 2;
    x=99;
    L: x+=3;
    return x;
}
static int cases(int x)
{
    switch(x) {
        if (0) { case 1: return 3; }
        case 2: return 4;
        default: return 5;
    }
}
static int nested(int x)
{
    if (x) goto L;
    if (0) { while(x) { L: return 8; } }
    return 6;
}
static int loop(void)
{
    int i, sum=0;
    for(i=0;i<4;++i) {
        if(i==1) continue;
        if(i==3) break;
        sum+=i;
    }
    return sum;
}
int main(void)
{
    if(branch(0)!=1 || branch(1)!=7) return 1;
    if(suffix(0)!=2 || suffix(1)!=4) return 2;
    if(cases(1)!=3 || cases(2)!=4 || cases(0)!=5) return 3;
    if(nested(0)!=6 || nested(1)!=8 || loop()!=2) return 4;
    return 0;
}
