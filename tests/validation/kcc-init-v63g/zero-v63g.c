struct __attribute__((packed)) p {
    unsigned pre:5;
    unsigned char a[3];
    unsigned post:7;
};
struct __attribute__((packed)) big {
    unsigned pre:5;
    unsigned char a[40];
    unsigned post:7;
};
static struct p s = { 17, { 11 }, 77 };
static struct big b = { 21, { 5 }, 93 };
int main(void)
{
    int i;
    if (s.pre!=17 || s.a[0]!=11 || s.a[1] || s.a[2] || s.post!=77) return 1;
    if (b.pre!=21 || b.a[0]!=5 || b.post!=93) return 2;
    for (i=1; i<40; ++i) if (b.a[i]) return 3;
    return 0;
}
