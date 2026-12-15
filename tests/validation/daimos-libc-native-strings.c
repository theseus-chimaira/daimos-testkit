/* Native 9-bit string tests; expected values and guards, no C duplicate. */
extern char *strcpy(char *,const char *);
extern char *strncpy(char *,const char *,unsigned int);
extern char *strcat(char *,const char *);
extern char *strncat(char *,const char *,unsigned int);
extern char *strchr(const char *,int);
extern char *strrchr(const char *,int);
extern unsigned int strcspn(const char *,const char *);
extern char *strtok(char *,const char *);
unsigned long __test_exit;
static char source[80],dest[80],reject[8];
static char token[20];

static char digit(unsigned int i)
{
        return (char)(1U+(i*173U)%511U);
}

static void prepare(unsigned int off,unsigned int len,
    unsigned int at,unsigned int prefix)
{
        unsigned int i;
        for(i=0;i<80U;++i) {
                source[i]=(char)0777;
                dest[i]=(char)0525;
        }
        for(i=0;i<len;++i)source[off+i]=digit(i);
        source[off+len]=0;
        for(i=0;i<prefix;++i)dest[at+i]=digit(i+7U);
        dest[at+prefix]=0;
}

static int check(unsigned int at,unsigned int prefix,
    unsigned int copied,unsigned int extent)
{
        unsigned int i;
        char want;
        for(i=0;i<80U;++i) {
                want=(char)0525;
                if(i>=at && i<at+prefix)
                        want=digit(i-at+7U);
                else if(i>=at+prefix && i<at+prefix+extent)
                        want=(i-at-prefix<copied)?digit(i-at-prefix):0;
                else if(i==at+prefix && !extent)
                        want=0;
                if(dest[i]!=want)return 1;
        }
        return 0;
}

int main(void)
{
        unsigned int a,b,n,k,m,i,j,limit;
        int target;
        char *p,*last;
#ifdef STRING_CURATED_SMALL
        limit=3U;
#elif defined(STRING_CURATED)
        limit=7U;
#else
        limit=23U;
#endif
        for(a=0;a<4U;++a)for(b=0;b<4U;++b)
        for(n=0;n<=limit;++n) {
                prepare(a,n,b,0);
                if(strcpy(dest+b,source+a)!=dest+b ||
                    check(b,0,n,n+1U))return 1;
                prepare(a,n,b,5U);
                if(strcat(dest+b,source+a)!=dest+b ||
                    check(b,5U,n,n+1U))return 2;
                for(k=0;k<=limit+1U;++k) {
                        m=k<n?k:n;
                        prepare(a,n,b,0);
                        if(k)dest[b]=(char)0525;
                        if(strncpy(dest+b,source+a,k)!=dest+b ||
                            check(b,0,m,k))return 3;
                        prepare(a,n,b,5U);
                        if(strncat(dest+b,source+a,k)!=dest+b ||
                            check(b,5U,m,m+1U))return 4;
                }
                prepare(a,n,b,0);
                for(i=0;i<=n+2U;++i) {
                        target=i==n?0:i==n+1U?0777:(int)(unsigned char)digit(i);
                        p=last=0;
                        for(j=0;j<=n;++j)
                                if((unsigned char)source[a+j]==
                                    (unsigned char)target) {
                                        if(!p)p=source+a+j;
                                        last=source+a+j;
                                }
                        if(strchr(source+a,target)!=p ||
                            strrchr(source+a,target)!=last)return 5;
                }
                reject[0]=digit(n/2U);reject[1]=0;
                if(strcspn(source+a,reject)!=(n?n/2U:0U))return 6;
                reject[0]=0;
                if(strcspn(source+a,reject)!=n)return 7;
        }
        if(strncpy(0,0,0)!=0)return 8;
        /* Repeated and changing delimiters, high 9-bit bytes, EOF. */
        token[0]=':';token[1]=':';token[2]='A';token[3]='B';
        token[4]=':';token[5]=':';token[6]='C';token[7]=(char)0777;
        token[8]='D';token[9]=0;
        if(strtok(token,":")!=token+2 || token[4])return 9;
        reject[0]=':';reject[1]=(char)0777;reject[2]=0;
        if(strtok(0,reject)!=token+6 || token[7])return 10;
        if(strtok(0,reject)!=token+8 || strtok(0,reject))return 11;
        token[0]=':';token[1]=':';token[2]=0;
        if(strtok(token,":") || strtok(0,":"))return 12;
        token[0]='X';token[1]=0;
        if(strtok(token,"")!=token || strtok(0,""))return 13;
        token[0]=0;
        if(strtok(token,""))return 14;
        return 0;
}
