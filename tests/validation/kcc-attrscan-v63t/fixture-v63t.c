/* Attributes are streaming lexical events, not declaration nodes. */
#define ATTR(n) __attribute__((n))
typedef unsigned int tiny ATTR(size(6ULL));
struct ATTR(packed) pair { char a; int b; };
static int [[unused __attribute__((weak))]] x;
static int f(void) ATTR(__noinline__) ATTR(unused(0x));
static int f(void) { return 7; }
static char ATTR(aligned(1)) a;
static char ATTR(aligned(2)) b;
static char ATTR(aligned(4)) c;
int main(void)
{
    tiny t=077;
    struct pair p;
    p.a=1; p.b=2;
    x=3; a=4; b=5; c=6;
    if(t!=077 || p.a+p.b+x+a+b+c+f()!=28) return 1;
    return 0;
}
