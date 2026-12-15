/* An ordinary call, multiple tail sites, or opaque assembly must not
   lose the outgoing argument reservation. Distinct arguments and
   observable call counts detect clobbering of caller-owned slots. */
#define NI __attribute__((noinline))
volatile unsigned fail_id, input = 11, seen, last;

static unsigned NI sink(unsigned a, unsigned b, unsigned c, unsigned d,
                        unsigned e, unsigned f)
{
    ++seen;
    return a + 3*b + 5*c + 7*d + 11*e + 13*f;
}

static unsigned NI sink_alt(unsigned a, unsigned b, unsigned c, unsigned d,
                            unsigned e, unsigned f)
{
    ++seen;
    return a + 3*b + 5*c + 7*d + 11*e + 13*f + 1;
}

static unsigned NI ordinary_then_tail(unsigned a, unsigned b, unsigned c,
                                      unsigned d, unsigned e, unsigned f)
{
    last = sink(a,b,c,d,e,f);
    return sink(f,e,d,c,b,a);
}

static unsigned NI multiple_tails(unsigned a, unsigned b, unsigned c,
                                  unsigned d, unsigned e, unsigned f)
{
    if (a & 1) return sink(a,b,c,d,e,f);
    return sink_alt(a,b,c,d,e,f);
}

static unsigned NI opaque_then_tail(unsigned a, unsigned b, unsigned c,
                                    unsigned d, unsigned e, unsigned f)
{
    __asm__ __volatile__ ("" : : : "memory");
    return sink(a,b,c,d,e,f);
}

int main(void)
{
    unsigned x, i, expected, reversed;
    for (i=0; i<32; ++i) {
        x=input+i;
        expected=x+3*(x+1)+5*(x+2)+7*(x+3)+11*(x+4)+13*(x+5);
        reversed=(x+5)+3*(x+4)+5*(x+3)+7*(x+2)+11*(x+1)+13*x;
        fail_id=1;
        if (ordinary_then_tail(x,x+1,x+2,x+3,x+4,x+5)!=reversed ||
            last!=expected || seen!=4*i+2) return 1;
        fail_id=2;
        if (multiple_tails(x,x+1,x+2,x+3,x+4,x+5)!=expected+!(x&1) ||
            seen!=4*i+3) return 2;
        fail_id=3;
        if (opaque_then_tail(x,x+1,x+2,x+3,x+4,x+5)!=expected ||
            seen!=4*i+4) return 3;
    }
    fail_id=0;
    return 0;
}
