/* Exercise all representation-dependent pointer casts through calls.
** Raw pointers are compared as unsigned target words, not dereferenced.
** This also checks the equality canonicalization of two S encodings.
*/
typedef unsigned _KCCtype_char16 u16;
typedef unsigned _KCCtype_char8 u8;
typedef unsigned long word;
#define NOINLINE __attribute__((noinline))
#define BP(p,s,a) (((word)(p) << 30) | ((word)(s) << 24) | (a))

static NOINLINE word from_void_char(void *p) { return (word)(char *)p; }
static NOINLINE word from_void_half(void *p) { return (word)(u16 *)p; }
static NOINLINE word to_exact8(u16 *p) { return (word)(u8 *)p; }
static NOINLINE word to_char(u16 *p) { return (word)(char *)p; }
static NOINLINE int eq(u16 *a, u16 *b) { return a == b; }
static volatile word native, logical, other, zero;
static volatile word wordaddr;
int main(void)
{
    native = BP(20,16,01234);
    logical = BP(35,1,01234);
    other = BP(17,1,01234);
    wordaddr = 01234;
    if (from_void_char((void *)BP(27,9,01234)) != BP(27,9,01234))
        return 1;
    if (from_void_char((void *)wordaddr) != BP(27,9,01234))
        return 2;
    if (from_void_half((void *)native) != native ||
        from_void_half((void *)logical) != logical ||
        from_void_half((void *)wordaddr) != native)
        return 3;
    if (to_exact8((u16 *)native) != BP(28,8,01234) ||
        to_exact8((u16 *)logical) != logical)
        return 4;
    if (to_char((u16 *)native) != BP(27,9,01234) ||
        to_char((u16 *)logical) != BP(27,9,01234))
        return 5;
    if (!eq((u16 *)native,(u16 *)logical) ||
        eq((u16 *)native,(u16 *)other))
        return 6;
    if (from_void_char((void *)zero) || from_void_half((void *)zero) ||
        to_exact8((u16 *)zero) || to_char((u16 *)zero) ||
        !eq((u16 *)zero,(u16 *)zero) ||
        eq((u16 *)native,(u16 *)zero))
        return 7;
    return 0;
}
