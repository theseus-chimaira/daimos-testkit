/* Type-name decisions must not require a keyword symbol. */
typedef unsigned int word;
#define int word
static int macro_type;
#undef int
#define KEY(a,b) a##b
static KEY(in,t) ordinary;
static __const__ int k=3;
static __volatile__ int v;
static __signed__ int signed_value=-1;
static int `return`=7;
static int x __attribute__((unused,const));
int main(void)
{
    typeof(int) i=(int)k;
    typeof(i) j=sizeof(word);
    _Alignas(int) char c;
    c=1;
    v=2;
    macro_type=3;
    ordinary=4;
    if (_Alignof(int)!=4 || sizeof(int)!=4 || j!=4) return 1;
    if (_Generic(i,int:1,default:0)!=1) return 2;
    if (i+c+v+macro_type+ordinary!=13) return 3;
    if (signed_value!=-1 || `return`!=7 || x) return 4;
    return 0;
}
