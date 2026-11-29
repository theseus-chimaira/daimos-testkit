/* VLA size and stride synthesis must retain the usual integer conversions. */
typedef unsigned _KCCtype_char16 u16;
typedef signed _KCCtype_int32 i32;
static volatile int calls;
static unsigned short bound(unsigned short n) { ++calls; return n; }

static int narrow(unsigned short n, const u16 m)
{
    int a[bound(n)][m];
    int (*p)[m] = a;
    a[1][2] = 17;
    return sizeof(a) == 24 && p[1][2] == 17 && p+1-a == 1;
}
static int exact(i32 n, volatile unsigned int m)
{
    char a[n][m];
    char (*p)[m] = a;
    a[1][2] = 31;
    return sizeof(a) == 6 && p[1][2] == 31 && p+1-a == 1;
}
static int longdim(unsigned long n, long m)
{
    int a[n][m];
    a[1][2] = 43;
    return sizeof(a) == 24 && a[1][2] == 43;
}
int main(void)
{
    if (!narrow(2,3) || calls != 1) return 1;
    if (!exact(2,3)) return 2;
    if (!longdim(2,3)) return 3;
    return 0;
}
