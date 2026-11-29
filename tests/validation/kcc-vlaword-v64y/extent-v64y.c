/* Address-sized VLA strides, including a fixed outer dimension.
** Exercise both word and native byte pointer updates. */
static volatile unsigned long long count = 3;
static volatile long long index = 1;
static int calls;
static unsigned long long bound(void) { ++calls; return count; }
static int wordrows(void)
{
    int a[2][bound()];
    int (*p)[count] = a;
    int (**pp)[count] = &p;
    a[0][0]=42;
    a[1][2]=19;
    if(sizeof(a)!=24 || calls!=1) return 1;
    if(p++!=a || (*p)[2]!=19) return 2;
    if(--(*pp)!=a || (*p)[0]!=42) return 3;
    if((p+=index)!=a+1 || p-a!=1) return 4;
    if((p-=index)!=a) return 5;
    return 0;
}
static int byterows(void)
{
    char a[2][count];
    char (*p)[count] = a;
    a[0][0]=17;
    a[1][2]=31;
    if(sizeof(a)!=6 || p[index][2]!=31) return 6;
    if(p++!=a || (*p)[2]!=31) return 7;
    if(--p!=a || (*p)[0]!=17) return 8;
    return 0;
}
static int regrows(void)
{
    int a[2][count];
    register int (*p)[count] = a;
    a[0][0]=11;
    a[1][0]=22;
    if(p++!=a || (*p)[0]!=22) return 11;
    if(--p!=a || (*p)[0]!=11) return 12;
    return 0;
}
static int fixed(void)
{
    int a[3] = {1,2,3};
    char b[3] = {4,5,6};
    int *p=a;
    char *q=b;
    if(p[index]!=2 || q[index]!=5) return 9;
    if(*(p+1LL)!=2 || *(q+1ULL)!=5) return 10;
    p+=2; q+=2;
    if(p[-index]!=2 || q[-index]!=5) return 13;
    return 0;
}
int main(void)
{
    int r=wordrows();
    if(r) return r;
    r=byterows();
    if(r) return r;
    r=regrows();
    return r ? r : fixed();
}
