/* One independently linked forwarding shape per CASE. Distinct input
   values detect corruption of overlapping caller-owned stack slots. */
#define NI __attribute__((noinline))
volatile unsigned fail_id, input = 11, seen;
#if CASE == 0
static unsigned NI sink(void) { return ++seen; }
#elif CASE == 1
static unsigned NI sink(unsigned a, unsigned b, unsigned c, unsigned d)
{ return a + 3*b + 5*c + 7*d + ++seen; }
#elif CASE == 5
static unsigned NI sink(unsigned a, unsigned b, unsigned c, unsigned d,
                        unsigned e, unsigned f, unsigned g, unsigned h)
{ return a + 3*b + 5*c + 7*d + 11*e + 13*f + 17*g + 19*h + ++seen; }
#else
static unsigned NI sink(unsigned a, unsigned b, unsigned c, unsigned d,
                        unsigned e, unsigned f)
{ return a + 3*b + 5*c + 7*d + 11*e + 13*f + ++seen; }
#endif
static unsigned NI forward(unsigned a, unsigned b, unsigned c, unsigned d,
                           unsigned e, unsigned f)
{
#if CASE == 0
    return sink();
#elif CASE == 1
    return sink(f,e,b,a);
#elif CASE == 2
    return sink(a,b,c,d,e,f);
#elif CASE == 3
    return sink(a,b,c,d,f,e);
#elif CASE == 4
    return sink(e,f,d,c,b,a);
#elif CASE == 5
    return sink(a,b,c,d,e,f,7,8);
#elif CASE == 6
    return sink(a,b,c,d,e+1,f+2);
#else
    return sink(a,b,c,d,e,f) + 1;
#endif
}
int main(void)
{
    unsigned i, x, r, want;
    for (i=0; i<32; ++i) {
        x=input+i;
        fail_id=i+1;
        r=forward(x,x+1,x+2,x+3,x+4,x+5);
#if CASE == 0
        want=i+1;
#elif CASE == 1
        want=(x+5)+3*(x+4)+5*(x+1)+7*x+i+1;
#elif CASE == 3
        want=x+3*(x+1)+5*(x+2)+7*(x+3)+11*(x+5)+13*(x+4)+i+1;
#elif CASE == 4
        want=(x+4)+3*(x+5)+5*(x+3)+7*(x+2)+11*(x+1)+13*x+i+1;
#elif CASE == 5
        want=x+3*(x+1)+5*(x+2)+7*(x+3)+11*(x+4)+13*(x+5)+17*7+19*8+i+1;
#elif CASE == 6
        want=x+3*(x+1)+5*(x+2)+7*(x+3)+11*(x+5)+13*(x+7)+i+1;
#else
        want=x+3*(x+1)+5*(x+2)+7*(x+3)+11*(x+4)+13*(x+5)+i+1;
#if CASE == 7
        ++want;
#endif
#endif
        if (r != want || seen != i+1) return 1;
    }
    fail_id=0;
    return 0;
}
