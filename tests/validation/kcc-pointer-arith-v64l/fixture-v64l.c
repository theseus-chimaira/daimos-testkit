/* Native exact-width and packed pointers use distinct element strides.
** Keep arithmetic results live through other operations and calls.
*/
typedef unsigned _KCCtype_char16 u16;
typedef unsigned _KCCtype_int32 u32;
#define NOINLINE __attribute__((noinline))
static u16 a[5] = { 1, 2, 3, 4, 5 };
static u32 b[5] = { 10, 11, 12, 13, 14 };
struct pack {
    unsigned int prefix:5;
    u16 a[5];
    u32 b[5];
    unsigned int suffix:4;
} __attribute__((packed));
static struct pack p;
static volatile int two = 2;
static volatile int calls;
static NOINLINE u16 *add16(u16 *v, int n) { return v+n; }
static NOINLINE u32 *add32(u32 *v, int n) { return v+n; }
static NOINLINE int diff16(u16 *a, u16 *b, int v)
{
    return v + (a-b) + (b-a)*2;
}
static NOINLINE int diff32(u32 *a, u32 *b, int v)
{
    return v + (a-b) + (b-a)*2;
}
static NOINLINE int check16(u16 *v)
{
    u16 *w = add16(v,two);
    u16 *x = w++;
    if (*x != 3 || *w != 4) return 1;
    if (*--w != 3 || *(w-two) != 1) return 2;
    if (diff16(w,v,17) != 15 || diff16(v,w,17) != 19) return 3;
    w += two;
    if (*w != 5 || *(w-=two) != 3) return 4;
    return 0;
}
static NOINLINE int check32(u32 *v)
{
    u32 *w = add32(v,two);
    u32 *x = w++;
    if (*x != 12 || *w != 13) return 1;
    if (*--w != 12 || *(w-two) != 10) return 2;
    if (diff32(w,v,17) != 15 || diff32(v,w,17) != 19) return 3;
    w += two;
    if (*w != 14 || *(w-=two) != 12) return 4;
    return 0;
}
int main(void)
{
    int i, r;
    p.prefix = 025;
    p.suffix = 011;
    for (i=0;i<5;++i) {
        p.a[i]=i+1;
        p.b[i]=i+10;
    }
    if ((r=check16(a))) return 10+r;
    if ((r=check16(p.a))) return 20+r;
    if ((r=check32(b))) return 30+r;
    if ((r=check32(p.b))) return 40+r;
    if (p.prefix != 025 || p.suffix != 011) return 50;
    return calls;
}
