/* Register permutations, repeated sources and deferred loads on tail
** transfers. Also exercise the private-image compatibility tail path. */
#define NOINLINE __attribute__((noinline))
struct pair { int a,b; };
static int global=9;
static volatile int input=3;
static NOINLINE int fold(int a,int b,int c,int d)
{
    return a+10*b+100*c+1000*d;
}
static NOINLINE int swap(int a,int b,int c,int d)
{
    return fold(b,a,d,c);
}
static NOINLINE int cycle(int a,int b,int c,int d)
{
    return fold(b,c,d,a);
}
static NOINLINE int fan(int a,int b,int c,int d)
{
    return fold(b,a,a,global);
}
static NOINLINE int ordinary(int a,int b,int c,int d)
{
    return fold(b,a,d,c)+1;
}
static NOINLINE int wide(struct pair p,int a,int b,int c)
{
    return p.a+10*p.b+100*a+1000*b+10000*c;
}
static NOINLINE int compat(struct pair p,int a,int b,int c)
{
    return wide(p,a,b,c);
}
int main(void)
{
    struct pair p={1,2};
    if (swap(1,2,input,4)!=3412) return 1;
    if (cycle(1,2,input,4)!=1432) return 2;
    if (fan(1,2,input,4)!=9112) return 3;
    if (ordinary(1,2,input,4)!=3413) return 4;
    if (compat(p,input,4,5)!=54321) return 5;
    return 0;
}
