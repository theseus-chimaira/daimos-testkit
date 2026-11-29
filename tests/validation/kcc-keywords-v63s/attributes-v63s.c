/* Attribute names are still ordinary identifiers outside attributes. */
#define ATTR(n) __attribute__((n))
typedef unsigned int tiny ATTR(__size__(6));
struct ATTR(packed) pair { char a; int b; };
static tiny packed;
static int aligned, __aligned__, unused, size, noreturn, noinline;
static int f(void) ATTR(__noinline__) ATTR(unused);
static int f(void) { return aligned + __aligned__ + unused + size +
                           noreturn + noinline + packed; }
int main(void)
{
    struct pair p;
    packed=077;
    aligned=1; __aligned__=2; unused=3; size=4; noreturn=5; noinline=6;
    p.a=7; p.b=123;
    return f()!=84 || p.a!=7 || p.b!=123;
}
