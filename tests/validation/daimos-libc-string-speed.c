/* Identical caller for old KCC string block and individual native members.
 * AAP counts whole workload instructions, including identical setup.
 * Vary lengths, alignments, hits, misses, bounded copies and token counts.
 */
extern char *strcpy(char *,const char *);
extern char *strncpy(char *,const char *,unsigned int);
extern char *strcat(char *,const char *);
extern char *strncat(char *,const char *,unsigned int);
extern char *strchr(const char *,int);
extern char *strrchr(const char *,int);
extern unsigned int strcspn(const char *,const char *);
extern char *strtok(char *,const char *);
unsigned long __test_exit;
static char src[64],dst[96];
static const char delim[]=":;";
int main(void)
{
        unsigned int i,j,n,a,b,count;
        char *p;
        for(i=0;i<32U;++i) {
                n=(i*7U)%32U;
                a=i%4U;b=(i/4U)%4U;
                count=(i*11U)%34U;
                for(j=0;j<n;++j)src[a+j]=(char)('A'+j%7U);
                src[a+n]=0;
#if KIND==1
                if(strcpy(dst+b,src+a)!=dst+b)return 1;
#elif KIND==2
                if(strncpy(dst+b,src+a,count)!=dst+b)return 2;
#elif KIND==3 || KIND==4
                for(j=0;j<n;++j)dst[b+j]='X';
                dst[b+n]=0;
#if KIND==3
                if(strcat(dst+b,src+a)!=dst+b)return 3;
#else
                if(strncat(dst+b,src+a,count)!=dst+b)return 4;
#endif
#elif KIND==5
                p=strchr(src+a,(i&1U)?'G':'Z');
                if(p!=((i&1U)&&n>6U?src+a+6U:0))return 5;
#elif KIND==6
                p=strrchr(src+a,(i&1U)?'A':'Z');
                if(p!=((i&1U)&&n?src+a+((n-1U)/7U)*7U:0))return 6;
#elif KIND==7
                if(strcspn(src+a,(i&1U)?"GZ":"XY")!=
                    ((i&1U)&&n>6U?6U:n))return 7;
#elif KIND==8
                for(j=0;j<n;++j)if(j%4U==0U)src[a+j]=':';
                p=strtok(src+a,delim);
                j=0;
                while(p){++j;p=strtok(0,delim);}
                if(j!=(n+2U)/4U)return 8;
#endif
        }
        return 0;
}
