/* Explicit LL must use the wide sign bit, not the narrow sign bit.
** Also exercise the shared #if accumulator and attribute spellings. */
#define BIG 34359738368LL
#define MAX71 2361183241434822606847ULL
#if MAX71 != 0x7fffffffffffffffffULL
#error wide preprocessing value changed
#endif
#if 68719476735UL != 0777777777777UL
#error narrow preprocessing value changed
#endif
typedef int __attribute__((size(0x10))) I16;
static int __attribute__((aligned(0x4))) aligned_word;
static volatile long long neg = -1LL;
static volatile unsigned long long max71 = MAX71;
int main(void)
{
    if (!(neg < BIG)) return 1;
    if (!(-1LL < BIG)) return 2;
    if (max71 != 0377777777777777777777777ULL) return 3;
    if (0b101010U != 052U || 68719476735UL != 0777777777777UL)
        return 4;
    if (sizeof(I16) != 2 || sizeof(aligned_word) != sizeof(int))
        return 5;
    return 0;
}
