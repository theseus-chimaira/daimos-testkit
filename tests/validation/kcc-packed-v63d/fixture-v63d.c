/* Exercise discarded and chained exact-byte copies, return-value copies,
 * and nested bit-offset aggregates with adjacent live fields. */
struct __attribute__((packed)) small { unsigned char a[5]; };
struct __attribute__((packed)) big { unsigned char a[19]; };
struct __attribute__((packed)) inner {
    unsigned a:11;
    unsigned b:23;
    unsigned char c;
};
struct __attribute__((packed)) outer {
    unsigned pre:5;
    struct inner in;
    unsigned post:6;
};
static struct small s[3];
static struct big b[4];
static struct outer o[3];
static struct big getbig(void) { return b[0]; }
static struct small getsmall(void) { return s[0]; }
int main(void)
{
    int i;
    for (i=0; i<5; ++i) s[0].a[i] = i+40;
    for (i=0; i<19; ++i) {
        b[0].a[i] = i+70;
        b[3].a[i] = i+130;
    }
    s[1] = getsmall();
    s[2] = s[1] = s[0];
    b[1] = getbig();
    b[2] = b[1] = b[0];
    b[0] = b[0];
    for (i=0; i<5; ++i)
        if (s[1].a[i] != i+40 || s[2].a[i] != i+40) return 1;
    for (i=0; i<19; ++i)
        if (b[0].a[i] != i+70 || b[1].a[i] != i+70 ||
            b[2].a[i] != i+70 || b[3].a[i] != i+130) return 2;
    o[0].in.a = 01234; o[0].in.b = 01234567; o[0].in.c = 0255;
    o[1].pre = 017; o[1].post = 055;
    o[2].pre = 013; o[2].post = 044;
    o[1].in = o[0].in;
    o[2].in = o[1].in = o[0].in;
    if (o[1].in.a != 01234 || o[1].in.b != 01234567 || o[1].in.c != 0255 ||
        o[2].in.a != 01234 || o[2].in.b != 01234567 || o[2].in.c != 0255) return 3;
    if (o[1].pre != 017 || o[1].post != 055 ||
        o[2].pre != 013 || o[2].post != 044) return 4;
    return 0;
}
