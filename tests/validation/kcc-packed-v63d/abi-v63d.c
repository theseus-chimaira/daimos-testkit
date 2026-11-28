/* Packed values at non-word-aligned addresses must survive ABI
 * calls, conditional merges, chained assignments and by-value args.
 * Exercise 3, 4 and 5-word aggregate return conventions. */
struct __attribute__((packed)) p3 { unsigned char a[9]; };
struct __attribute__((packed)) p4 { unsigned char a[13]; };
struct __attribute__((packed)) p5 { unsigned char a[19]; };
static struct p3 a[4];
static struct p4 b[4];
static struct p5 c[4];
static struct p3 ret3(void) { return a[1]; }
static struct p4 ret4(void) { return b[1]; }
static struct p5 ret5(void) { return c[1]; }
static int arg3(struct p3 x)
{
    return x.a[0] == 11 && x.a[8] == 19;
}
static int arg4(struct p4 x)
{
    return x.a[0] == 21 && x.a[12] == 33;
}
static int arg5(struct p5 x)
{
    return x.a[0] == 41 && x.a[18] == 59;
}
static volatile int choose;
int main(void)
{
    int i;
    for (i=0; i<9; ++i) a[1].a[i] = i+11;
    for (i=0; i<13; ++i) b[1].a[i] = i+21;
    for (i=0; i<19; ++i) c[1].a[i] = i+41;
    a[0].a[8] = 77; a[3].a[0] = 78;
    b[0].a[12] = 87; b[3].a[0] = 88;
    c[0].a[18] = 97; c[3].a[0] = 98;
    a[2] = ret3(); b[2] = ret4(); c[2] = ret5();
    if (!arg3(a[2]) || !arg4(b[2]) || !arg5(c[2])) return 1;
    choose = 1;
    a[2] = choose ? ret3() : a[1];
    b[2] = choose ? (b[1] = ret4()) : b[1];
    c[2] = choose ? (c[1] = ret5()) : c[1];
    choose = 0;
    a[2] = choose ? ret3() : a[1];
    b[2] = choose ? ret4() : b[1];
    c[2] = choose ? ret5() : c[1];
    if (!arg3(a[1] = a[2]) || !arg4(b[1] = b[2]) ||
        !arg5(c[1] = c[2])) return 2;
    for (i=0; i<9; ++i) if (a[2].a[i] != i+11) return 3;
    for (i=0; i<13; ++i) if (b[2].a[i] != i+21) return 4;
    for (i=0; i<19; ++i) if (c[2].a[i] != i+41) return 5;
    if (a[0].a[8] != 77 || a[3].a[0] != 78 ||
        b[0].a[12] != 87 || b[3].a[0] != 88 ||
        c[0].a[18] != 97 || c[3].a[0] != 98) return 6;
    if (ret3().a[8] != 19 || ret4().a[12] != 33 ||
        ret5().a[18] != 59) return 7;
    return 0;
}
