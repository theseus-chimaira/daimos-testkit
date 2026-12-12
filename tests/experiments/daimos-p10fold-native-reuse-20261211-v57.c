/* Native regression for the exact V57 folded library objects. */
#include "dobj.h"
extern int strcmp(const char *, const char *);
extern void *malloc(unsigned int);
extern void *calloc(unsigned int, unsigned int);
extern void *realloc(void *, unsigned int);
extern void free(void *);

kword_t __test_exit;
static kword_t disk_v57[8], heap_v57[256];
static unsigned int position_v57, writes_v57, reads_v57;
static kword_t break_v57;

int dsys_read_words(int fd, kword_t *dst, unsigned int n)
{
        unsigned int i;
        ++reads_v57;
        if (fd != 7 || n > 8U-position_v57) return -1;
        for (i=0;i<n;++i) dst[i]=disk_v57[position_v57++];
        return (int)n;
}
int dsys_write_words(int fd, kword_t *src, unsigned int n)
{
        unsigned int i;
        ++writes_v57;
        if (fd != 7 || n > 8U-position_v57) return -1;
        for (i=0;i<n;++i) disk_v57[position_v57++]=src[i];
        return (int)n;
}
kword_t dsys_seek(int fd,kword_t off,unsigned int whence)
{
        (void)whence;
        if(fd!=7 || off>8UL) return (kword_t)-1;
        position_v57=(unsigned int)off;
        return off;
}
int dsys_writechar(int fd,int ch) { (void)fd; (void)ch; return 0; }
kword_t dsys_brk(kword_t address)
{
        kword_t lo=(kword_t)(unsigned long)heap_v57;
        if (!break_v57) break_v57=lo;
        if (!address) return break_v57;
        if (address<lo || address>lo+256UL) return (kword_t)-1;
        break_v57=address;
        return address;
}

int main(void)
{
        kword_t word,*a,*b;
        unsigned int i;
        /* Both identical nd_read_at / nd_write_at error epilogues. */
        word=0123456701234UL;
        if(nd_read_at(7,9UL,&word,1U)!=-1 || word!=0123456701234UL || reads_v57) return 1;
        if(nd_write_at(7,9UL,&word,1U)!=-1 || writes_v57) return 2;
        if(nd_write_at(7,3UL,&word,1U)!=0 || disk_v57[3]!=word) return 3;
        word=0;
        if(nd_read_at(7,3UL,&word,1U)!=0 || word!=0123456701234UL) return 4;
        if(nd_read_at(7,8UL,&word,1U)!=-1 || nd_write_at(7,8UL,&word,1U)!=-1) return 5;
        /* Sink attach and inactive flush share a return sequence. */
        if(u_text_sink_flush()!=0 || u_text_sink_attach(-1)!=-1) return 6;
        if(u_text_sink_attach(7)!=0 || u_text_sink_attach(7)!=-1) return 7;
        position_v57=0;
        if(u_putc(7,'A') || u_text_sink_flush()!=0 || disk_v57[0]!=((1UL<<30)|1UL) || disk_v57[1]!=(041UL<<30)) return 8;
        if(u_text_sink_detach()!=0 || u_text_sink_flush()!=0) return 9;
        /* strcmp's final POPJ shares the GCC startup return. */
        if(strcmp("","") || strcmp("ABC","ABC") || strcmp("A","B")>=0 || strcmp("B","A")<=0) return 10;
        /* heap_data_words shares the name-word rounding helper. */
        for(i=0;i<=63U;++i) if(nd_name_words(i)!=(i+3U)/4U) return 11;
        a=(kword_t *)malloc(5U*sizeof(kword_t));
        if(!a) return 12;
        for(i=0;i<5;++i) a[i]=0200UL+i;
        b=(kword_t *)calloc(3U,sizeof(kword_t));
        if(!b || b[0] || b[1] || b[2]) return 13;
        a=(kword_t *)realloc(a,9U*sizeof(kword_t));
        if(!a) return 14;
        for(i=0;i<5;++i) if(a[i]!=0200UL+i) return 15;
        free(b);free(a);
        return 0;
}
