/* Lexing the same spelling through macro expansion and direct source
 * must produce the exact target image, with the original suffix type. */
#define FP_MACRO 0x1.0000000000000008p0
#define MAKE_FLOAT(x) x##F
#define MACRO_VALUE MAKE_FLOAT(1.00000000745058059692382812500000000000001)
typedef union { double d; unsigned long w[2]; } D;
typedef union { float f; unsigned long w; } F;
static const D d = { FP_MACRO };
static const F f = { MACRO_VALUE };
static const long double ld = 0x1.8p0L;
static const float zero = 1e-100F;
int main(void)
{
    if (d.w[0] != 0201400000000UL || d.w[1] != 1) return 1;
    if (f.w != 0201400000001UL) return 2;
    if (ld != 1.5L || zero != 0.0F) return 3;
    if (sizeof(0.0F) != sizeof(float) ||
        sizeof(0.0L) != sizeof(long double)) return 4;
    return 0;
}
