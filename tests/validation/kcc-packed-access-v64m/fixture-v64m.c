/* Check native and packed access, single lvalue evaluation, assignment
** result, signed conversion and preservation of surrounding bits. */
typedef unsigned _KCCtype_char16 u16;
typedef signed _KCCtype_char16 s16;
typedef unsigned _KCCtype_int32 u32;
#define NOINLINE __attribute__((noinline))
static volatile int calls;
static u16 a[2];
static u32 b[2];
struct packed {
    unsigned pre:5;
    u16 a[2];
    u32 b[2];
    unsigned post:4;
} __attribute__((packed));
static struct packed x;
static NOINLINE u16 *once16(u16 *p) { ++calls; return p; }
static NOINLINE u32 *once32(u32 *p) { ++calls; return p; }
static NOINLINE int check16(u16 *p)
{
    calls=0;
    if ((*once16(p)=0177777U)!=0177777U || calls!=1) return 1;
    if ((*once16(p)+=2)!=1 || calls!=2) return 2;
    if ((*once16(p))++!=1 || calls!=3 || *p!=2) return 3;
    if (--*once16(p)!=1 || calls!=4 || *p!=1) return 4;
    if ((s16)*p!=1) return 5;
    return 0;
}
static NOINLINE int check32(u32 *p)
{
    calls=0;
    if ((*once32(p)=037777777777U)!=037777777777U || calls!=1) return 1;
    if ((*once32(p)+=2)!=1 || calls!=2) return 2;
    if ((*once32(p))++!=1 || calls!=3 || *p!=2) return 3;
    if (--*once32(p)!=1 || calls!=4 || *p!=1) return 4;
    return 0;
}
int main(void)
{
    int r;
    x.pre=025; x.post=011;
    x.a[1]=01234; x.b[1]=01234567;
    if ((r=check16(a))) return 10+r;
    if ((r=check16(x.a))) return 20+r;
    if ((r=check32(b))) return 30+r;
    if ((r=check32(x.b))) return 40+r;
    if (x.pre!=025 || x.post!=011 ||
        x.a[1]!=01234 || x.b[1]!=01234567) return 50;
    return 0;
}
