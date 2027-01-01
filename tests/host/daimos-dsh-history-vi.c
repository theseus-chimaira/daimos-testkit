/* Reuse the history cache fixture and its actual S6REC reader backend. */
#define DSH_ENABLE_COMPLETION 0
#define HISTORY_TEST_ENTRY history_cache_regression
#include "daimos-dsh-history-cache.c"
#undef main
#include <string.h>
static const unsigned char *input;
static unsigned int beeps;
int dsys_readchar(int fd)
{
        (void)fd;
        return *input ? *input++ : -1;
}
int u_putc(int fd,int ch)
{
        (void)fd;
        if(ch==007) ++beeps;
        return 0;
}
int u_put_s6(int fd,const kword_t *words)
{
        (void)fd;(void)words;return 0;
}
const kword_t *dsh_var_view(const struct dsh_state *st,const struct dsh_s6 *name,
    unsigned int *len)
{
        (void)st;(void)name;*len=0;return 0;
}
int dsys_getpid(void) {return 12;}
int dsys_getcwd(kword_t *p,unsigned int n) {(void)p;(void)n;return -1;}
static void pack_line(struct dsh_line *line,const char *s)
{
        unsigned int i;
        dsh_line_clear(line);
        for(i=0;s[i];++i)
                line->words[i/6U]|=(kword_t)(s[i]-040)<<(30U-6U*(i%6U));
        line->len=i;
}
static int equal_line(const struct dsh_line *line,const char *s)
{
        unsigned int i;
        for(i=0;s[i];++i)
                if(dsh_line_get(line,i)!=s[i]) return 0;
        return i==line->len;
}
static void seed(void)
{
        dsh_history_discard();file_size=0;budget=1000;fail_write=0;
        refuse_close=0;active=0;dsh_history_persistent=1;dsh_prompt_more=0;
        dsh_s6_clear(&dsh_history_path);
        (void)dsh_s6_append(&dsh_history_path,'H');
        pack_line(&dsh_input_line,"ECHO FIRST RED");dsh_history_add();
        pack_line(&dsh_input_line,"ECHO SECOND BLUE");dsh_history_add();
        pack_line(&dsh_input_line,"ECHO THIRD RED");dsh_history_add();
        pack_line(&dsh_input_line,"TRUE");dsh_history_add();
}
static int run(const char *keys,const char *want,unsigned int bells)
{
        input=(const unsigned char *)keys;beeps=0;
        return dsh_getline_tty(&dsh_main_state)==0 &&
            equal_line(&dsh_input_line,want) && beeps==bells && !active;
}
int main(void)
{
        struct dsh_line query,got;
        unsigned int opens;
        if(history_cache_regression()) return 1;
        seed();if(!run("draft\033kkjj\r","DRAFT",0)) return 2;
        seed();if(!run("\033kkj\r","TRUE",0)) return 3;
        seed();if(!run("\033/RED\rn\r","ECHO FIRST RED",0)) return 4;
        seed();if(!run("\033?RED\rn\r","ECHO THIRD RED",0)) return 5;
        seed();if(!run("keep\033/NOMATCH\r\r","KEEP",1)) return 6;
        seed();if(!run("keep\033/RED\033\r","KEEP",1)) return 7;
        seed();if(!run("\033k0rj\r","JRUE",0)) return 8;
        seed();if(!run("\020\r","TRUE",0)) return 9;
        seed();if(!run("\033/RED\rnn\r","ECHO FIRST RED",1)) return 10;
        seed();dsh_history_discard();opens=reads;
        pack_line(&query,"RED");
        if(dsh_history_lookup(0,1,&query,0,&got)!=2 ||
            !equal_line(&got,"ECHO THIRD RED") || reads!=opens+1 || active) return 11;
        opens=reads;pack_line(&query,"!ECHO");
        if(dsh_history_expand(&query)!=1 || !equal_line(&query,"ECHO THIRD RED") ||
            reads!=opens+1 || active) return 12;
        opens=reads;pack_line(&query,"NO MATCH");
        if(dsh_history_lookup(0,1,&query,0,&got) || reads!=opens+1 || active) return 13;
        seed();dsh_history_discard();budget=0;
        if(!run("\033/RED\rn\r","ECHO FIRST RED",0) || used) return 14;
        seed();dsh_prompt_more=1;
        if(!run("KEEP\033k\r","KEEP",1)) return 15;
        seed();if(!run("ECHO OLD\0330rZu\r","ECHO OLD",0)) return 16;
        seed();if(!run("DRAFT\033ku\r","TRUE",1)) return 17;
        seed();if(!run("DRAFT\033kju\r","DRAFT",1)) return 18;
        seed();if(!run("DRAFT\0330x/NOMATCH\ru\r","DRAFT",1)) return 19;
        seed();if(!run("\033k0x u\r","TRUE",1)) return 20;
        /* A literal VI pattern may itself begin with an exclamation mark;
         * only a command designator skips it and anchors the search. */
        pack_line(&query,"!ECHO");pack_line(&got,"X !ECHO");
        if(!dsh_history_match(&got,&query,0) || dsh_history_match(&got,&query,1))return 21;
        pack_line(&got,"ECHO FIRST");
        if(dsh_history_match(&got,&query,0) || !dsh_history_match(&got,&query,1))return 22;
        seed();if(!run("\033/^ECHO .*R[ED][ED]$\rn\r","ECHO FIRST RED",0)) return 23;
        seed();if(!run("KEEP\033/[\r\r","KEEP",1)) return 24;
        seed();dsh_history_discard();budget=0;
        if(!run("KEEP\033/.*RED\r\r","KEEP",1) || used) return 25;
        seed();dsh_history_discard();
        puts("DSH VI history, search and undo: 24/24 PASS");return 0;
}
