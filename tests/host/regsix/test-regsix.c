/* Shared host/native tests of raw SIXBIT input and explicit bounds. */
#include "regsix.h"
kword_t __test_exit;

static kword_t code[128], work[8], pat[16], text[16];
static kword_t cw[512], longtext[256];
static struct regsix_match cm[3];
static struct regsix re;
static struct regsix_match match;

static unsigned int pack(kword_t *dst, const char *src)
{
    unsigned int n, i;
    for (i = 0; i < 16; ++i) dst[i] = 0;
    for (n = 0; src[n]; ++n)
        dst[n/6] |= (kword_t)(src[n]-040) << (30-6*(n%6));
    return n;
}

static int check(const char *p, const char *s, int flags, int want,
                 int begin, int end)
{
    unsigned int pn, sn;
    int rc;
    pn = pack(pat,p); sn = pack(text,s);
    re.code = code; re.capacity = 128;
    rc = regsix_comp(&re,pat,pn,flags);
    if (rc) return rc == want && want < 0;
    rc = regsix_exec(&re,text,sn,0,&match,work,8);
    return rc == want && (rc != REGSIX_OK ||
           (match.start == begin && match.end == end));
}

int main(void)
{
    if (!check("AB","XXABAB",0,0,2,4)) return 1;
    if (!check("AB","AX",0,1,0,0)) return 2;
    if (!check("A*","BAAA",0,0,0,0)) return 3;
    if (!check("^A*B$","AAAB",0,0,0,4)) return 4;
    if (!check("^A*B$","AAABC",0,1,0,0)) return 5;
    if (!check("[A-Z]*","ABC-ABC",0,0,0,3)) return 6;
    if (!check("[^A-Z]","A  ",0,0,1,2)) return 7;
    if (!check("A\\@<2,4\\@>","AAAAA",0,0,0,4)) return 8;
    if (!check("A@<2,4@>","BAAAAA",REGSIX_ERE,0,1,5)) return 9;
    if (!check("A@!AB","AB",REGSIX_ERE,0,0,2)) return 10;
    if (!check("A\\@!AB","AB",0,0,0,2)) return 11;
    if (!check("A@@!B","A@!B",REGSIX_ERE,0,0,4)) return 12;
    if (!check("A!B","A!B",0,0,0,3)) return 13;
    if (!check("A@<4,2@>","AAAA",REGSIX_ERE,REGSIX_BADPAT,0,0)) return 14;
    if (!check("[A","A",0,REGSIX_BADPAT,0,0)) return 15;
    if (!check("A@<2,@>","AAAA",REGSIX_ERE,0,0,4)) return 16;
    if (!check("A+","AAA",REGSIX_ERE,0,0,3)) return 17;
    if (!check("A?B","B",REGSIX_ERE,0,0,1)) return 18;
    if (!check("A.B","A B",0,0,0,3)) return 19;
    if (!check("","",0,0,0,0)) return 20;
    if (!check("[^A]","_",0,0,0,1)) return 21;
    if (!check("[A-Z]","_",0,1,0,0)) return 22;
    if (!check("A@<0@>B","B",REGSIX_ERE,0,0,1)) return 23;
    if (!check("A@<0,1@>B","AB",REGSIX_ERE,0,0,2)) return 24;
    if (!check("AB@!A","AB",REGSIX_ERE,0,0,2)) return 25;
    if (!check("AAAAAAAB","XAAAAAAAB",0,0,1,9)) return 26;
    if (!check("A@<40@>","AAAAAAAAAA",REGSIX_ERE,1,0,0)) return 27;
    if (!check("\\(A\\)","A",0,0,0,1)) return 28;
    if (!check("A\\1","AA",0,REGSIX_UNSUPPORTED,0,0)) return 29;
    if (!check("A\\","A",0,REGSIX_BADPAT,0,0)) return 30;
    /* Failed compile must not publish a partial program or overrun
     * the caller's capacity. Dirty subject padding must not match. */
    re.capacity=1; code[1]=012345670123UL;
    if (regsix_comp(&re,pat,pack(pat,"AB"),0)!=REGSIX_SPACE ||
        re.used || code[1]!=012345670123UL) return 31;
    re.capacity=128;
    if (regsix_comp(&re,pat,pack(pat,"^A"),0)!=0) return 32;
    pack(text,"AAA");
    if (regsix_exec(&re,text,3,1,&match,work,8)!=REGSIX_NOMATCH)
        return 33;
    if (regsix_exec(&re,text,3,0,&match,work,1)!=REGSIX_SPACE)
        return 34;
    if (regsix_comp(&re,pat,pack(pat,"B"),0)!=0) return 35;
    pack(text,"AB");
    if (regsix_exec(&re,text,1,0,&match,work,8)!=REGSIX_NOMATCH)
        return 36;
    if (!check("[[:DIGIT:]]","1",0,0,0,1)) return 37;
    if (!check("\\<A","A",0,0,0,1)) return 38;
    if (!check("(A@!AB)C","ABC",REGSIX_ERE,0,0,3)) return 39;
    if (!check("((A)B)C","ABC",REGSIX_ERE,0,0,3)) return 40;
    if (!check("(A)@!B","B",REGSIX_ERE,0,0,1)) return 41;
    if (!check("(A","A",REGSIX_ERE,REGSIX_BADPAT,0,0)) return 42;
    if (!check("A)","A",REGSIX_ERE,REGSIX_BADPAT,0,0)) return 43;
    if (!check("(A)*","A",REGSIX_ERE,0,0,1)) return 44;
    if (!check("()B","B",REGSIX_ERE,0,0,1)) return 45;
    if (!check("(((((((((A)))))))))","A",REGSIX_ERE,REGSIX_SPACE,0,0)) return 46;
    if (!check("(AB)+","ABABX",REGSIX_ERE,0,0,4)) return 47;
    if (!check("(A@!BC)*D","ABCAD",REGSIX_ERE,0,0,5)) return 48;
    if (!check("([A-B]C)@<2,3@>","ACBCACX",REGSIX_ERE,0,0,6)) return 49;
    if (!check("(AB)@<0,2@>C","ABABC",REGSIX_ERE,0,0,5)) return 50;
    if (!check("(AB)@<0,2@>C","C",REGSIX_ERE,0,0,1)) return 51;
    if (!check("(AB)@<0@>C","C",REGSIX_ERE,0,0,1)) return 52;
    if (!check("(A*)*B","AAAB",REGSIX_ERE,0,0,4)) return 53;
    if (!check("()*B","B",REGSIX_ERE,0,0,1)) return 54;
    if (!check("(AB)?C","C",REGSIX_ERE,0,0,1)) return 55;
    if (!check("(AB)@<2,@>C","ABABABC",REGSIX_ERE,0,0,7)) return 56;
    if (!check("(AB)+","ABABX",REGSIX_ERE|REGSIX_CAPTURE,0,0,4))
        return 57;
    if (!check("(A@!BC)*D","ABCAD",REGSIX_ERE|REGSIX_CAPTURE,0,0,5))
        return 58;
    if (!check("([A-B]C)@<2,3@>","ACBCACX",
               REGSIX_ERE|REGSIX_CAPTURE,0,0,6)) return 59;
    if (!check("(A)(B)(C)(D)(E)(F)(G)(H)(I)(J)","ABCDEFGHIJ",
               REGSIX_ERE|REGSIX_CAPTURE,REGSIX_SPACE,0,0)) return 60;
    if (regsix_comp(&re,pat,pack(pat,"((A)B)+"),
                    REGSIX_ERE|REGSIX_CAPTURE)) return 61;
    pack(text,"XABAB");
    if (regsix_captures(&re,text,5,0,cm,2,cw,512) ||
        cm[0].start!=1 || cm[0].end!=5 ||
        cm[1].start!=3 || cm[1].end!=5 ||
        cm[2].start!=3 || cm[2].end!=4) return 62;
    if (regsix_captures(&re,text,5,0,cm,2,cw,1)!=REGSIX_SPACE)
        return 63;
    if (regsix_comp(&re,pat,pack(pat,"(A)?()B"),
                    REGSIX_ERE|REGSIX_CAPTURE)) return 64;
    pack(text,"B");
    if (regsix_captures(&re,text,1,0,cm,2,cw,512) ||
        cm[1].start!=-1 || cm[1].end!=-1 ||
        cm[2].start!=0 || cm[2].end!=0) return 65;
    if (regsix_comp(&re,pat,pack(pat,"(A@!AB)(B?)"),
                    REGSIX_ERE|REGSIX_CAPTURE)) return 66;
    pack(text,"AB");
    if (regsix_captures(&re,text,2,0,cm,2,cw,512) ||
        cm[0].start!=0 || cm[0].end!=2) return 67;
    if (regsix_comp(&re,pat,pack(pat,"(A*)*B"),
                    REGSIX_ERE|REGSIX_CAPTURE)) return 68;
    pack(text,"AAAB");
    if (regsix_captures(&re,text,4,0,cm,1,cw,512) ||
        cm[0].end!=4) return 69;
    {
        unsigned int need;
        need=2U*(re.used+(re.used+1U)/2U+(re.used+35U)/36U);
        cw[need]=012345670123UL;
        if (regsix_captures(&re,text,4,0,cm,1,cw,need) ||
            cw[need]!=012345670123UL) return 70;
        cm[0].start=123;
        if (regsix_captures(&re,text,4,0,cm,1,cw,need-1U)
            !=REGSIX_SPACE || cm[0].start!=123) return 71;
    }
    pack(text,"CCCC");
    if (regsix_captures(&re,text,4,0,cm,1,cw,512)
        !=REGSIX_NOMATCH || cm[0].start!=123) return 72;
    {
        unsigned int i;
        kword_t fill;
        fill=0;
        for (i=0;i<6U;++i) fill=(fill<<6)|070UL;
        for (i=0;i<256U;++i) longtext[i]=fill;
        if (regsix_comp(&re,pat,pack(pat,"AB"),0)) return 73;
        if (regsix_exec(&re,longtext,1536,0,&match,work,8)
            !=REGSIX_NOMATCH) return 74;
        longtext[255]=(fill&~07777UL)|04142UL;
        if (regsix_exec(&re,longtext,1536,0,&match,work,8)
            || match.start!=1534 || match.end!=1536) return 75;
        if (regsix_exec(&re,longtext,1535,0,&match,work,8)
            !=REGSIX_NOMATCH) return 76;
        if (regsix_exec(&re,longtext,1536,1535,&match,work,8)
            !=REGSIX_NOMATCH) return 77;
    }
    if (!check("AB.*C","XXABXXC",REGSIX_ERE,0,2,7)) return 78;
    if (!check("A*B","XXB",REGSIX_ERE,0,2,3)) return 79;
    if (!check("AB@!C","XXC",REGSIX_ERE,0,2,3)) return 80;
    if (!check("AB.*C","AXABXXC",REGSIX_ERE,0,2,7)) return 81;
    if (!check("\\<AB\\>","XAB AB AB_",0,0,4,6)) return 82;
    if (!check("\\<AB\\>","_AB AB1",REGSIX_ERE,1,0,0)) return 83;
    if (!check("\\<","",0,1,0,0)) return 84;
    if (!check("AB\\>","AB",0,0,0,2)) return 85;
    if (!check("\\<*","A",0,REGSIX_BADPAT,0,0)) return 86;
    if (regsix_comp(&re,pat,pack(pat,"\\<(AB)\\>"),
                    REGSIX_ERE|REGSIX_CAPTURE)) return 87;
    pack(text,"XAB AB");
    if (regsix_captures(&re,text,6,0,cm,1,cw,512) ||
        cm[0].start!=4 || cm[0].end!=6 ||
        cm[1].start!=4 || cm[1].end!=6) return 88;
    if (!check("[[:ALPHA:][:DIGIT:]]+","-AB12_",REGSIX_ERE,0,1,5)) return 89;
    if (!check("[^[:SPACE:]]+"," AB ",REGSIX_ERE,0,1,3)) return 90;
    if (!check("[[:LOWER:]]","A",0,1,0,0)) return 91;
    if (!check("[[:XDIGIT:]]+","G9AFG",REGSIX_ERE,0,1,4)) return 92;
    if (!check("[[:UNKNOWN:]]","A",0,REGSIX_BADPAT,0,0)) return 93;
    if (!check("[[:PUNCT:]]","A_",0,0,1,2)) return 94;
    if (!check("[A-[:DIGIT:]]","A",0,REGSIX_BADPAT,0,0)) return 95;
    if (!check("A.*B","XA.*BY",REGSIX_LITERAL,0,1,5)) return 96;
    if (!check("A.*B","AXXB",REGSIX_LITERAL,1,0,0)) return 97;
    if (!check("[","X[Y",REGSIX_LITERAL,0,1,2)) return 98;
    if (!check("","ABC",REGSIX_LITERAL,0,0,0)) return 99;
    /* The restricted whole-subject glob member must not require regex
     * compilation, a work bitmap or captures. */
    {
        static kword_t quote[3];
        int i,j,n,want;
        pack(pat,"*A?B*");
        pack(text,"XXA1BYY");
        if (!regsix_glob(text,7,pat,0,0,5)) return 100;
        pack(text,"XXABYY");
        if (regsix_glob(text,6,pat,0,0,5)) return 101;
        pack(pat,"*A*A*B");
        pack(text,"AAAAABAAB");
        if (!regsix_glob(text,9,pat,0,0,6)) return 102;
        if (regsix_glob(text,8,pat,0,0,6)) return 103;
        pack(pat,"*?*");
        if (regsix_glob(0,0,pat,0,0,3)) return 104;
        if (!regsix_glob(0,0,pat,0,0,1)) return 105;
        if (!regsix_glob(0,0,0,0,0,0)) return 106;
        if (regsix_glob(text,1,pat,0,2,1) ||
            regsix_glob(text,-1,pat,0,0,1) ||
            regsix_glob(0,1,pat,0,0,1) ||
            regsix_glob(text,1,0,0,0,1)) return 107;
        /* Match every offset across the two 32-bit mask boundaries and
         * every slot of every packed word. Dirty padding stays irrelevant. */
        for (i=0;i<16;++i) pat[i]=0;
        for (j=0;j<64;++j) pat[j/6]|=037UL<<(30-6*(j%6));
        for (i=0;i<64;++i) {
            /* Raw SIXBIT question mark occupies digit 037. */
            quote[i/32]=1UL<<(i%32);
            pack(text,"?");
            if (!regsix_glob(text,1,pat,quote,i,i+1)) return 108;
            pack(text,"A");
            if (regsix_glob(text,1,pat,quote,i,i+1) ||
                !regsix_glob(text,1,pat,0,i,i+1)) return 109;
            quote[i/32]=0;
        }
        /* Exhaustive single-component glob with one optional star,
         * comparing against a direct predicate on subject length. */
        pack(pat,"A*B");
        for (n=0;n<12;++n) {
            for (i=0;i<16;++i) text[i]=0;
            for (i=0;i<n;++i)
                text[i/6]|=041UL<<(30-6*(i%6));
            if (n) {
                i=n-1;
                text[i/6]=(text[i/6]&~(077UL<<(30-6*(i%6))))|
                    (042UL<<(30-6*(i%6)));
            }
            want=n>=2;
            if (regsix_glob(text,n,pat,0,0,3)!=want) return 110;
        }
    }
    return 0;
}
