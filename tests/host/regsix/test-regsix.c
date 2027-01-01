/* Shared host/native tests of raw SIXBIT input and explicit bounds. */
#include "regsix-internal.h"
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
    {
        static kword_t output[12], expected[16];
        static struct regsix_match groups[10];
        unsigned int n,i;
        pack(text,"ABCDEFGH");
        groups[0].start=1; groups[0].end=7;
        groups[1].start=2; groups[1].end=4;
        groups[2].start=-1; groups[2].end=-1;
        groups[9].start=7; groups[9].end=8;
        n=pack(pat,"\\1-&-\\9-\\2-\\&");
        if(regsix_expand(output,72,pat,n,text,8,groups,9)!=14) return 111;
        pack(expected,"CD-BCDEFG-H--&");
        for(i=0;i<3;++i) if(output[i]!=expected[i]) return 112;
        if(regsix_expand(output,13,pat,n,text,8,groups,9)!=REGSIX_SPACE)
            return 113;
        n=pack(pat,"\\3");
        if(regsix_expand(output,72,pat,n,text,8,groups,2)!=REGSIX_BADPAT)
            return 114;
        n=pack(pat,"\\");
        if(regsix_expand(output,72,pat,n,text,8,groups,9)!=REGSIX_BADPAT)
            return 115;
        n=pack(pat,"[A-C][!X-Z]*");
        if(!regsix_glob(text,8,pat,0,0,n)) return 116;
        pack(text,"AZ");
        if(regsix_glob(text,2,pat,0,0,n)) return 117;
        n=pack(pat,"*[B-D]Z");
        pack(text,"XXABZ");
        if(!regsix_glob(text,5,pat,0,0,n)) return 118;
        n=pack(pat,"[A");
        pack(text,"[A");
        if(!regsix_glob(text,2,pat,0,0,n)) return 119;
        n=pack(pat,"[]]");
        pack(text,"]");
        if(!regsix_glob(text,1,pat,0,0,n)) return 120;
    }
    /* Capture copies at all source and destination byte alignments.
     * Dirty output and a guard word expose padding and extra writes. */
    {
        static kword_t output[16], expected[16];
        static struct regsix_match groups[1];
        static const char subject[]="ABCDEFGHIJKLMNOPQRSTUVWXYZ012345";
        char replacement[16], want[32];
        unsigned int a,b,c,i,n;
        pack(text,subject);
        for(a=0;a<6;++a) for(b=0;b<6;++b) for(c=0;c<=14;++c) {
            for(i=0;i<b;++i) replacement[i]=want[i]='X';
            replacement[b]='&'; replacement[b+1]='Y'; replacement[b+2]=0;
            for(i=0;i<c;++i) want[b+i]=subject[a+i];
            want[b+c]='Y'; want[b+c+1]=0;
            n=pack(pat,replacement);
            pack(expected,want);
            groups[0].start=a; groups[0].end=a+c;
            for(i=0;i<16;++i) output[i]=0777777777777UL;
            if(regsix_expand(output,b+c+1,pat,n,text,32,groups,0)!=(int)(b+c+1))
                return 128;
            for(i=0;i<(b+c+6)/6;++i) if(output[i]!=expected[i]) return 129;
            if(output[i]!=0777777777777UL) return 130;
            if(regsix_expand(output,b+c,pat,n,text,32,groups,0)!=REGSIX_SPACE)
                return 131;
        }
        if(regsix_expand(0,0,0,0,0,0,groups,0)!=0 ||
            regsix_expand(0,1,0,0,0,0,groups,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,0,1,0,0,groups,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,pat,0,0,1,groups,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,pat,0,text,0,0,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,pat,0,text,0,groups,10)!=REGSIX_BADPAT ||
            regsix_expand(output,01000000U,pat,0,text,0,groups,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,pat,01000000U,text,0,groups,0)!=REGSIX_BADPAT ||
            regsix_expand(output,1,pat,0,text,01000000U,groups,0)!=REGSIX_BADPAT)
            return 132;
        n=pack(pat,"&");
        groups[0].start=3; groups[0].end=2;
        if(regsix_expand(output,16,pat,n,text,32,groups,0)!=REGSIX_BADPAT)
            return 133;
        groups[0].end=33;
        if(regsix_expand(output,16,pat,n,text,32,groups,0)!=REGSIX_BADPAT)
            return 134;
        groups[0].start=-1; output[0]=0777777777777UL;
        if(regsix_expand(output,0,pat,n,text,32,groups,0)!=0 ||
            output[0]!=0777777777777UL) return 135;
    }
    /* Exercise every native digit against all supported named classes.
     * Compile once per class so this also tests repeated executions. */
    {
        static const char *names[]={
            "[[:ALNUM:]]","[[:ALPHA:]]","[[:BLANK:]]","[[:CNTRL:]]",
            "[[:DIGIT:]]","[[:GRAPH:]]","[[:LOWER:]]","[[:PRINT:]]",
            "[[:PUNCT:]]","[[:SPACE:]]","[[:UPPER:]]","[[:XDIGIT:]]"
        };
        unsigned int i,c;
        int alpha,digit,want,rc;
        for(i=0;i<sizeof(names)/sizeof(names[0]);++i) {
            re.code=code; re.capacity=128;
            if(regsix_comp(&re,pat,pack(pat,names[i]),0)) return 121;
            for(c=0;c<64;++c) {
                alpha=c>=041U && c<=072U;
                digit=c>=020U && c<=031U;
                switch(i) {
                case 0: want=alpha || digit; break;
                case 1: case 10: want=alpha; break;
                case 2: case 9: want=c==0; break;
                case 3: case 6: want=0; break;
                case 4: want=digit; break;
                case 5: want=c!=0; break;
                case 7: want=1; break;
                case 8: want=c && !alpha && !digit; break;
                default: want=digit || (c>=041U && c<=046U); break;
                }
                text[0]=(kword_t)c<<30;
                rc=regsix_exec(&re,text,1,0,&match,work,8);
                if(rc!=(want?REGSIX_OK:REGSIX_NOMATCH)) return 122;
            }
        }
    }
    /* Every ordered pair of SIXBIT digits at a boundary crossing a
     * packed-word edge. Also cover both subject edges and zero length. */
    {
        unsigned int a,b,i;
        int before,after;
        for(a=0;a<64;++a) {
            before=(a>=020U && a<=031U) || (a>=041U && a<=072U) || a==077U;
            for(b=0;b<64;++b) {
                after=(b>=020U && b<=031U) || (b>=041U && b<=072U) || b==077U;
                text[0]=a;
                text[1]=(kword_t)b<<30;
                if(RX_DIGIT(text,5)!=a || RX_DIGIT(text,6)!=b) return 123;
                if(regsix_boundary(text,6,7,RX_BOW)!=(!before && after) ||
                    regsix_boundary(text,6,7,RX_EOW)!=(before && !after)) return 124;
            }
            text[0]=(kword_t)a<<30;
            if(regsix_boundary(text,0,1,RX_BOW)!=before ||
                regsix_boundary(text,1,1,RX_EOW)!=before ||
                regsix_boundary(text,0,1,RX_EOW) ||
                regsix_boundary(text,1,1,RX_BOW)) return 125;
        }
        if(regsix_boundary(0,0,0,RX_BOW) || regsix_boundary(0,0,0,RX_EOW)) return 126;
        for(i=0;i<96;++i) {
            text[i/6]=0777777777777UL;
            if(RX_DIGIT(text,i)!=077U) return 127;
        }
    }
    return 0;
}
