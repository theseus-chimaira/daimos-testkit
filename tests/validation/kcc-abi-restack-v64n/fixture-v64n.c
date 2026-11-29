/* ABI holes from a stack-only three-word aggregate, split pairs and
** hidden return addresses. Distinct values expose overwritten slots. */
struct triple { int a,b,c; };
struct pair { int a,b; };
struct big { int a,b,c,d,e; };
static volatile int x=7, y=11;
#define NOINLINE __attribute__((noinline))
static NOINLINE int holes(struct triple t, int a, int b, int c)
{
    return t.a+2*t.b+4*t.c+8*a+16*b+32*c;
}
static NOINLINE int split(int a, int b, int c, struct pair p, int d)
{
    return a+2*b+4*c+8*p.a+16*p.b+32*d;
}
static NOINLINE struct big hidden(int a, int b, struct pair p, int c)
{
    struct big r;
    r.a=a; r.b=b; r.c=p.a; r.d=p.b; r.e=c;
    return r;
}
int main(void)
{
    struct triple t={1,2,3};
    struct pair p={4,5};
    struct big r;
    if (holes(t,x,y,13)!=665) return 1;
    if (split(1,2,3,p,x)!=353) return 2;
    r=hidden(x,y,p,13);
    if (r.a!=7 || r.b!=11 || r.c!=4 || r.d!=5 || r.e!=13)
        return 3;
    return 0;
}
