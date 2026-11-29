/* Nested ordinary and packed static initializers, gaps, byte arrays,
** local static objects, addresses, string padding and wide fields. */
struct inner { char s[7]; int i; unsigned a:5; unsigned b:31; };
struct outer { int a; struct inner b[2]; char s[5]; int z; };
static struct outer x={3,{{"abc",7,17,01234567},
                         {"xy",11,3,0777}},"test",19};
struct __attribute__((packed)) small {
    unsigned pre:5;
    unsigned _KCCtype_char16 v;
    unsigned post:7;
};
static struct small p[4]={{25,0123456,93},{7,02345,17}};
static int *ptr=&x.b[1].i;
static int check(void)
{
    static struct inner local={"hi",23,5,0177};
    return local.s[0]=='h' && !local.s[3] && local.i==23 &&
        local.a==5 && local.b==0177;
}
int main(void)
{
    if (x.a!=3 || x.b[0].s[2]!='c' || x.b[0].s[5] ||
        x.b[0].i!=7 || x.b[0].a!=17 || x.b[0].b!=01234567)
        return 1;
    if (*ptr!=11 || x.b[1].s[1]!='y' || x.b[1].b!=0777 ||
        x.s[3]!='t' || x.s[4] || x.z!=19)
        return 2;
    if (p[0].pre!=25 || p[0].v!=0123456 || p[0].post!=93 ||
        p[1].v!=02345 || p[2].pre || p[3].post)
        return 3;
    return !check();
}
