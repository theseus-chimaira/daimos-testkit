/* Independent, character-at-a-time oracle for the production packed editor. */
#include "edcore.h"

#define CAPACITY 180U
#define GUARD 0123456701234UL

static kword_t actual[38], expected[38];
static unsigned int len;

static unsigned int
pattern(unsigned int i, unsigned int bits)
{
        return (i * 37U + 17U) & ((1U << bits) - 1U);
}

static void
put(kword_t *words, unsigned int pos, unsigned int code, unsigned int bits)
{
        unsigned int slots, shift;

        slots = 36U / bits;
        shift = 36U - (pos % slots + 1U) * bits;
        words[1U + pos / slots] |= (kword_t)code << shift;
}

static void
reset(unsigned int n, unsigned int bits)
{
        unsigned int i;

        for (i = 0U; i < 38U; ++i)
                actual[i] = expected[i] = 0;
        actual[0] = expected[0] = GUARD;
        actual[37] = expected[37] = GUARD;
        if (bits == EDCORE_SIXBIT)
                actual[31] = expected[31] = GUARD;
        for (i = 0U; i < n; ++i)
                put(actual, i, pattern(i, bits), bits);
        len = n;
}

static int
same(void)
{
        unsigned int i;

        for (i = 0U; i < 38U; ++i)
                if (actual[i] != expected[i])
                        return 0;
        return 1;
}

/* Select the link-time specialization in the test oracle only. */
static int
insert(kword_t *words, unsigned int *length, unsigned int capacity,
    unsigned int pos, unsigned int code, unsigned int bits)
{
        if (bits == EDCORE_SIXBIT)
                return edcore_s6_edit(words, length, capacity, pos, (int)code);
        return edcore_a7_edit(words, length, capacity, pos, (int)code);
}

static int
erase(kword_t *words, unsigned int *length, unsigned int pos,
    unsigned int bits)
{
        if (bits == EDCORE_SIXBIT)
                return edcore_s6_edit(words, length, CAPACITY, pos, EDCORE_ERASE);
        return edcore_a7_edit(words, length, CAPACITY, pos, EDCORE_ERASE);
}

static int
check(unsigned int n, unsigned int pos, unsigned int bits)
{
        unsigned int i, code;

        reset(n, bits);
        code = (1U << bits) - 1U;
        if (n < CAPACITY) {
                for (i = 0U; i < n; ++i)
                        put(expected, i < pos ? i : i + 1U,
                            pattern(i, bits), bits);
                put(expected, pos, code, bits);
                if (insert(actual + 1, &len, CAPACITY, pos,
                    code, bits) != 0 || len != n + 1U || !same())
                        return 1;
                /* Insertion followed by deletion must restore the exact
                 * packed representation, including unused fields. */
                reset(n, bits);
                for (i = 0U; i < n; ++i)
                        put(expected, i, pattern(i, bits), bits);
                if (insert(actual + 1, &len, CAPACITY, pos,
                    code, bits) != 0 ||
                    erase(actual + 1, &len, pos, bits) != 0 ||
                    len != n || !same())
                        return 2;
        }
        if (pos < n) {
                reset(n, bits);
                for (i = 0U; i < n; ++i)
                        if (i != pos)
                                put(expected, i < pos ? i : i - 1U,
                                    pattern(i, bits), bits);
                if (erase(actual + 1, &len, pos, bits) != 0 ||
                    len != n - 1U || !same())
                        return 3;
        }
        return 0;
}

static int
reject(unsigned int bits)
{
        unsigned int i;

        reset(CAPACITY, bits);
        for (i = 0U; i < CAPACITY; ++i)
                put(expected, i, pattern(i, bits), bits);
        if (insert(actual + 1, &len, CAPACITY, 0U, 0U, bits) != -1 ||
            insert(actual + 1, &len, CAPACITY + 1U, len + 1U,
                0U, bits) != -1 ||
            insert(actual + 1, &len, CAPACITY + 1U, 0U,
                1U << bits, bits) != -1 ||
            erase(actual + 1, &len, len, bits) != -1 ||
            len != CAPACITY || !same())
                return 4;
        return 0;
}

/* Test independent range operations through the same library used by VI. */
static int range(unsigned int bits, unsigned int n, unsigned int pos,
    unsigned int count)
{
        unsigned int i;
        int rc;
        reset(n,bits);
        for(i=0;i<n;++i)
                if(i<pos || i>=pos+count)
                        put(expected,i<pos?i:i-count,pattern(i,bits),bits);
        rc=bits==6U?edcore_s6_erase_range(actual+1,&len,pos,count):
                    edcore_a7_erase_range(actual+1,&len,pos,count);
        return rc || len!=n-count || !same();
}
static int replace(unsigned int bits,unsigned int n,unsigned int pos)
{
        unsigned int i,code=(1U<<bits)-1U;
        int rc;
        reset(n,bits);
        for(i=0;i<n;++i) put(expected,i,i==pos?code:pattern(i,bits),bits);
        rc=bits==6U?edcore_s6_replace(actual+1,len,pos,(int)code):
                    edcore_a7_replace(actual+1,len,pos,(int)code);
        return rc || len!=n || !same();
}
static int range_reject(unsigned int bits)
{
        unsigned int i;
        int rc;
        reset(180U,bits);
        for(i=0;i<len;++i) put(expected,i,pattern(i,bits),bits);
        if(bits==6U) {
                rc=edcore_s6_erase_range(actual+1,&len,179U,2U)!=-1 ||
                    edcore_s6_erase_range(actual+1,&len,181U,0U)!=-1 ||
                    edcore_s6_replace(actual+1,len,180U,0)!=-1 ||
                    edcore_s6_replace(actual+1,len,0U,64)!=-1 ||
                    edcore_s6_replace(actual+1,len,0U,-1)!=-1 ||
                    edcore_s6_replace(actual+1,01000000U,0U,1)!=-1 ||
                    edcore_s6_erase_range(actual+1,&len,0U,01000000U)!=-1 ||
                    edcore_s6_erase_range(actual+1,&len,01000000U,0U)!=-1 ||
                    edcore_s6_edit(actual+1,&len,01000000U,0U,1)!=-1 ||
                    edcore_s6_edit(actual+1,&len,180U,0U,-2)!=-1 ||
                    edcore_s6_edit(0,&len,180U,0U,0)!=-1 ||
                    edcore_s6_edit(actual+1,0,180U,0U,0)!=-1 ||
                    edcore_s6_erase_range(0,&len,0U,0U)!=-1 ||
                    edcore_s6_erase_range(actual+1,0,0U,0U)!=-1 ||
                    edcore_s6_replace(0,len,0U,0)!=-1;
        } else {
                rc=edcore_a7_erase_range(actual+1,&len,179U,2U)!=-1 ||
                    edcore_a7_erase_range(actual+1,&len,181U,0U)!=-1 ||
                    edcore_a7_replace(actual+1,len,180U,0)!=-1 ||
                    edcore_a7_replace(actual+1,len,0U,128)!=-1;
        }
        return rc || len!=180U || !same();
}

/* Pure undo API, without linking the transcript renderer. */
static int undo_test(unsigned int bits)
{
        struct edcore_undo undo;
        kword_t saved[38];
        unsigned int i,n;
        reset(180U,bits);
        for(i=0;i<len;++i) put(expected,i,pattern(i,bits),bits);
        saved[0]=saved[37]=GUARD;
        undo.words=saved+1;undo.state=0;
        if(bits==6U) {
                edcore_s6_undo_save(&undo,actual+1,len,17U,1);
                if(edcore_s6_erase_range(actual+1,&len,3U,155U)) return 1;
                edcore_s6_undo_save(&undo,actual+1,len,3U,1);
                if(edcore_s6_undo_restore(&undo,actual+1,&len)) return 2;
                if(edcore_s6_undo_restore(&undo,actual+1,&len)!=-1) return 3;
        } else {
                edcore_a7_undo_save(&undo,actual+1,len,17U,1);
                if(edcore_a7_erase_range(actual+1,&len,3U,155U)) return 1;
                edcore_a7_undo_save(&undo,actual+1,len,3U,1);
                if(edcore_a7_undo_restore(&undo,actual+1,&len)) return 2;
                if(edcore_a7_undo_restore(&undo,actual+1,&len)!=-1) return 3;
        }
        if(len!=180U || undo.cursor!=17U || undo.state || !same() ||
            saved[0]!=GUARD || saved[37]!=GUARD) return 4;
        reset(0U,bits);undo.state=0;
        if(bits==6U) {
                edcore_s6_undo_save(&undo,actual+1,len,0U,0);
                if(edcore_s6_edit(actual+1,&len,180U,0U,1)) return 5;
                if(edcore_s6_undo_restore(&undo,actual+1,&len)) return 6;
        } else {
                edcore_a7_undo_save(&undo,actual+1,len,0U,0);
                if(edcore_a7_edit(actual+1,&len,180U,0U,1)) return 5;
                if(edcore_a7_undo_restore(&undo,actual+1,&len)) return 6;
        }
        n=36U/bits;
        return len || !n || !same();
}

static int
splice_test(unsigned int bits)
{
        static kword_t replacement[38];
        unsigned int n, pos, cut, add, i;
        int rc;

        for (i=0;i<38U;++i) replacement[i]=0;
        for (i=0;i<180U;++i) put(replacement,i,pattern(i+7U,bits),bits);
        for (n=0;n<=24U;n+=3U)
                for (pos=0;pos<=n;++pos)
                        for (cut=0;cut<=n-pos;cut+=3U)
                                for (add=0;add<=18U;add+=3U) {
                                        reset(n,bits);
                                        for(i=0;i<pos;++i) put(expected,i,pattern(i,bits),bits);
                                        for(i=0;i<add;++i) put(expected,pos+i,pattern(i+7U,bits),bits);
                                        for(i=pos+cut;i<n;++i) put(expected,i-cut+add,pattern(i,bits),bits);
                                        if(bits==6U) rc=edcore_s6_splice(actual+1,&len,CAPACITY,pos,cut,replacement+1,add);
                                        else rc=edcore_a7_splice(actual+1,&len,CAPACITY,pos,cut,replacement+1,add);
                                        if(rc || len!=n-cut+add || !same()) return 1;
                                }
        return 0;
}

int
main(void)
{
        unsigned int bits, n, pos, count;
        int rc;

        for (bits = 6U; bits <= 7U; ++bits) {
                for (n = 0U; n <= CAPACITY; ++n) {
#ifdef EDCORE_NATIVE_SMALL
                        if (n > 12U && n < 174U)
                                continue;
#endif
                        for (pos = 0U; pos <= n; ++pos) {
#ifdef EDCORE_NATIVE_SMALL
                                if (n > 12U && pos > 7U && pos + 7U < n)
                                        continue;
#endif
                                rc = check(n, pos, bits);
                                if (rc != 0)
                                        return rc + (int)(bits - 6U) * 10;
                                if(pos<n && replace(bits,n,pos)) return 21;
                                for(count=0U;count<=n-pos;++count) {
#ifdef EDCORE_NATIVE_SMALL
                                        if(count>8U && count+8U<n-pos) continue;
#else
                                        if(n>24U && count>12U && count+12U<n-pos && count%6U) continue;
#endif
                                        if(range(bits,n,pos,count)) return 22;
                                }
                        }
                }
                if(splice_test(bits)) return 25;
                if(range_reject(bits)) return 23;
                if(undo_test(bits)) return 24;
                rc = reject(bits);
                if (rc != 0)
                        return rc;
        }
        return 0;
}
