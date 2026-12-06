/* Exercise the native71 DAIMOS formatter's external variadic ABI.
 * Compile independently with KCC, GCC base, and GCC PDP-6.
 * Physical D-format operands keep the expected values independent of
 * compiler constant folding and the conversion routine under test. */
extern int sprintf(char *, char *, ...);
extern int printf(char *, ...);
typedef union { double d; unsigned long w[2]; } df;
static volatile df input;
static volatile float single = -2.5f;
#ifdef __GNUC__
/* Force the selected GCC DF arithmetic helpers to run before formatting. */
static volatile double lhs = 6.0, rhs = 2.0;
#endif
static char buf[64];
static int same(const char *a, const char *b)
{
    while (*a && *a == *b) { ++a; ++b; }
    return *a == *b;
}
static int check(unsigned long hi, unsigned long lo, char *want)
{
    int n, len;
    input.w[0] = hi; input.w[1] = lo;
    n = sprintf(buf, "%.0f", input.d);
    if (!want) return n == -1;
    for (len=0; want[len]; ++len) ;
    return n == len && same(buf,want);
}
int main(void)
{
    int n;
    if (!check(0202500000000UL,0UL,"2")) return 11;
    if (!check(0202700000000UL,0UL,"4")) return 12;
    if (!check(0244400000000UL,0UL,"34359738368")) return 13;
    if (!check(0244777777777UL,0377400000000UL,"68719476735")) return 14;
    if (!check(0244777777777UL,0377600000000UL,0)) return 15;
    if (!check(0245400000000UL,0UL,0)) return 16;
    if (!check(0533400000000UL,0400000000000UL,"-34359738368")) return 17;
    if (!check(0533000000000UL,0400400000000UL,"-68719476735")) return 18;
    if (!check(0533000000000UL,0400200000000UL,0)) return 19;
    n=sprintf(buf,"%d:%+.0f:%s:%08.0F",-7,single,"OK",5.0);
    if (n!=17 || !same(buf,"-7:-2:OK:00000005")) return 20;
    if (sprintf(buf,"%.1f",5.0)!=-1) return 21;
#ifdef __GNUC__
    input.d = (lhs * rhs + rhs) / rhs - lhs;
    if (sprintf(buf,"%.0f",input.d)!=1 || !same(buf,"1")) return 23;
    if (sprintf(buf,"%.0f",-input.d)!=2 || !same(buf,"-1")) return 24;
#endif
    if (printf("FLOAT-V107: %+.0f %s %.0f\n",single,"OK",5.0)<=0) return 22;
    return 0;
}
