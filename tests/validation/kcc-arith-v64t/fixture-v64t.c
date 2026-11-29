/* Exercise scalar dispatch, integer widths and side-effecting packed updates.
** Volatile inputs keep the operations visible to the generator. */
static volatile int x = -17, y = 5;
static volatile unsigned u = 0777777777777, v = 3;
static volatile long long a = -25, b = 3;
static volatile float f = 6.0, g = 2.0;
static volatile double d = 8.0, e = 2.0;
typedef unsigned _KCCtype_char16 U16;
struct __attribute__((packed)) item { unsigned pad:5; U16 n; unsigned tail:7; };
static struct item items[2] = {{17,012345,3},{9,7,5}};
static int calls;
static struct item *get(void) { ++calls; return items; }
static unsigned step(U16 *p) { unsigned old=(*p)++; return old + ++(*p); }
int main(void)
{
    int i=x,j=y;
    unsigned k=u,l=v;
    long long w=a,z=b;
    float q=f,r=g;
    double m=d,n=e;
    if (i+j!=-12 || i-j!=-22 || i*j!=-85 || i/j!=-3 || i%j!=-2)
        return 1;
    if (k*l!=0777777777775 || k/l!=0252525252525 || k%l!=0)
        return 2;
    if ((i>>2)!=-5 || (k>>1)!=0377777777777 ||
        (j<<2)!=20 || (j&3)!=1 || (j^3)!=6 || (j|3)!=7)
        return 3;
    i=17; i+=j; i-=2; i*=2; i/=7; i%=3; i<<=1; i>>=1; i&=7; i^=1; i|=8;
    if(i!=11) return 4;
    if (w+z!=-22 || w-z!=-28 || w*z!=-75 || (w>>z)!=-4 ||
        (z<<z)!=24 || (z&1)!=1 || (z^1)!=2 || (z|4)!=7)
        return 5;
    if (q+r!=8.0 || q-r!=4.0 || q*r!=12.0 || q/r!=3.0 ||
        m+n!=10.0 || m-n!=6.0 || m*n!=16.0 || m/n!=4.0)
        return 6;
    if ((U16)x!=65519 || (int)(signed _KCCtype_char16)x!=-17 ||
        (int)(signed _KCCtype_char16)a!=-25)
        return 7;
    if (get()->n++!=012345 || --get()->n!=012345 || calls!=2 ||
        items[0].pad!=17 || items[0].tail!=3)
        return 8;
    { U16 ordinary=10;
      if(step(&ordinary)!=22 || ordinary!=12) return 9;
    }
    return 0;
}
