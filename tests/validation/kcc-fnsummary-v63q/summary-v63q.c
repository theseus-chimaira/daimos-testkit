/* Function-wide divide counts and scratch-register requirements. */
static long long divs(long long a,long long b)
{
    volatile long long x=a/b;
    volatile long long y=a%b;
    return x+y+a/(-8LL)+a/8LL+a/(-1LL);
}
static unsigned long long udivs(unsigned long long a,unsigned long long b)
{
    volatile unsigned long long x=a/b;
    return x+a%b;
}
static int scalar(int a,int b) { return a+b+3; }
static int direct(int a,int b) { return scalar(a,b)+1; }
static int indirect(int (*f)(int,int),int a,int b) { return f(a,b); }
struct trio { char a[3]; };
static int step(register struct trio *p)
{
    ++p;
    return p->a[0];
}
int main(void)
{
    struct trio t[2]={{1,2,3},{4,5,6}};
    if(divs(23,5)!=-16) return 1;
    if(udivs(23,5)!=7) return 2;
    if(direct(2,3)!=9 || indirect(scalar,2,3)!=8) return 3;
    if(step(t)!=4) return 4;
    return 0;
}
