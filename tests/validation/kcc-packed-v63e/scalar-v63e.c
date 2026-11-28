/* Exercise signed/unsigned crossing fields, scalar padding, raw register
 * extraction and preservation of surrounding bits. */
typedef unsigned _KCCtype_char16 u16;
struct __attribute__((packed)) small {
    unsigned pre:5;
    u16 x;
    signed int y:13;
    unsigned post:7;
};
struct normal {
    unsigned a:30;
    signed long long b:53;
    unsigned c:9;
};
static struct small s[3];
static struct normal n;
static struct small get(void) { return s[0]; }
int main(void)
{
    s[0].pre=27; s[0].post=93;
    s[0].x=0123456; s[0].y=-1234;
    s[1]=s[0];
    s[1].x+=7; s[1].y-=3;
    if (s[1].x!=0123465 || s[1].y!=-1237 ||
        s[1].pre!=27 || s[1].post!=93) return 1;
    if (get().x!=0123456 || get().y!=-1234 ||
        get().pre!=27 || get().post!=93) return 2;
    n.a=01234567; n.c=0777;
    n.b=-1234567890123LL;
    if (n.b!=-1234567890123LL ||
        n.a!=01234567 || n.c!=0777) return 3;
    n.b+=123LL;
    if (n.b!=-1234567890000LL ||
        n.a!=01234567 || n.c!=0777) return 4;
    return 0;
}
