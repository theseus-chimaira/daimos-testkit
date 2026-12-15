/* Compare arithmetic on a symbolic address against the same value
 * retrieved through a volatile object. No assumed pointer encoding. */
unsigned long words[8];
unsigned char bytes[16];
volatile unsigned long word_base, byte_base, value, observed;
unsigned long __test_exit;
int main(void)
{
        unsigned long n,w,b;
        word_base=(unsigned long)words;
        byte_base=(unsigned long)(bytes+3);
        value=012345670123UL;
        n=value;
        w=word_base;
        b=byte_base;
#define CHECK(e,r,id) do { observed=(e); if(observed!=(r))return id; } while(0)
        CHECK(n-7UL-(unsigned long)words,n-7UL-w,1);
        CHECK(n-((unsigned long)words+7UL),n-(w+7UL),2);
        CHECK(n-((unsigned long)words-7UL),n-(w-7UL),3);
        CHECK((n-(unsigned long)words)+7UL,n-w+7UL,4);
        CHECK(n+(7UL-(unsigned long)words),n+7UL-w,5);
        CHECK((unsigned long)words-(n+7UL),w-(n+7UL),6);
        CHECK(n-7UL-(unsigned long)(bytes+3),n-7UL-b,7);
        CHECK(n-((unsigned long)(bytes+3)+7UL),n-(b+7UL),8);
        CHECK(n-((unsigned long)(bytes+3)-7UL),n-(b-7UL),9);
        CHECK((n-(unsigned long)(bytes+3))+7UL,n-b+7UL,10);
        CHECK(n+(7UL-(unsigned long)(bytes+3)),n+7UL-b,11);
        CHECK((unsigned long)(bytes+3)-(n+7UL),b-(n+7UL),12);
        return 0;
}
