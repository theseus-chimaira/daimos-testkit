/* Exercise the exact compiled MAKE string helper bodies on native CPUs. */
extern unsigned int make_strlen(const char *);
extern int make_streq(const char *, const char *);
unsigned int __test_exit;
static char a[72], b[72];
int main(void)
{
        unsigned int x,y,n,i;
        if (make_strlen((const char *)0)!=0U ||
            make_streq((const char *)0,(const char *)0) ||
            make_streq(a,(const char *)0) || make_streq((const char *)0,b))
                return 1;
        for (x=0;x<4U;++x) for (y=0;y<4U;++y) for (n=0;n<64U;++n) {
                for (i=0;i<n;++i) a[x+i]=b[y+i]=(char)(1U+(i*19U)%511U);
                a[x+n]=b[y+n]=0;
                if (make_strlen(a+x)!=n || make_strlen(b+y)!=n ||
                    !make_streq(a+x,b+y)) return 2;
                b[y+n]=(char)0777U; b[y+n+1]=0;
                if (make_streq(a+x,b+y) || make_streq(b+y,a+x)) return 3;
                b[y+n]=0;
                if (n) {
                        b[y+n-1]=(char)(((unsigned int)(unsigned char)a[x+n-1])^0400U);
                        if (make_streq(a+x,b+y) || make_streq(b+y,a+x)) return 4;
                }
        }
        return 0;
}
