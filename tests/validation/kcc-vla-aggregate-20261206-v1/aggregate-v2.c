/* Exercise both large hidden-result and small register-result aggregates
 * across dynamic frames, while checking the VLA stays unchanged. */
struct large { unsigned int a,b,c,d,e; };
struct small { unsigned int a,b,c; };
struct large large_value(unsigned int n)
{
    struct large r;
    r.a=n; r.b=n+1U; r.c=n+2U; r.d=n+3U; r.e=n+4U;
    return r;
}
struct small small_value(unsigned int n)
{
    struct small r;
    r.a=n; r.b=n+1U; r.c=n+2U;
    return r;
}
struct large dynamic_large(unsigned int n)
{
    volatile unsigned int a[n];
    struct large r;
    a[0]=123U; a[n-1U]=456U;
    r=large_value(10U);
    if (a[0]!=123U || a[n-1U]!=456U) r.a=0U;
    return r;
}
unsigned int dynamic_small(unsigned int n)
{
    volatile unsigned int a[n];
    struct small r;
    a[0]=123U; a[n-1U]=456U;
    r=small_value(20U);
    if (a[0]!=123U || a[n-1U]!=456U) return 0U;
    return r.a+r.b+r.c;
}
struct four { unsigned int a,b,c,d; };
struct four four_value(unsigned int n)
{
    struct four r;
    r.a=n; r.b=n+1U; r.c=n+2U; r.d=n+3U;
    return r;
}
unsigned int dynamic_four(unsigned int n)
{
    volatile unsigned int a[n];
    struct four r;
    a[0]=123U; a[n-1U]=456U;
    r=four_value(30U);
    if (a[0]!=123U || a[n-1U]!=456U) return 0U;
    return r.a+r.b+r.c+r.d;
}
struct large large_many(unsigned int a, unsigned int b, unsigned int c,
                        unsigned int d, unsigned int e)
{
    struct large r;
    r.a=a; r.b=b; r.c=c; r.d=d; r.e=e;
    return r;
}
struct large dynamic_many(unsigned int n)
{
    volatile unsigned int a[n];
    struct large r;
    a[0]=123U; a[n-1U]=456U;
    r=large_many(10U,11U,12U,13U,14U);
    if (a[0]!=123U || a[n-1U]!=456U) r.a=0U;
    return r;
}
int main(int argc, void *argv)
{
    struct large r;
    unsigned int n=(unsigned int)argc+5U;
    (void)argv;
    /* Separate invocation modes, so an earlier failure cannot
     * prevent testing the smaller register-return paths. */
    if (argc==2) return dynamic_small(n)!=63U;
    if (argc==3) return dynamic_four(n)!=126U;
    if (argc==4) r=dynamic_many(n);
    else r=dynamic_large(n);
    if (r.a!=10U || r.b!=11U || r.c!=12U ||
        r.d!=13U || r.e!=14U) return 1;
    return 0;
}
