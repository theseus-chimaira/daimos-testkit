/* Reuse the V44 filesystem and real private-FD ownership tests. Extend
 * the backend with the generated bundle and visible process/user/device
 * records. No executor action, no file mutation. */
#define main legacy_main
#define dsys_open old_open
#define dsys_read_words old_read_words
#define dsys_dirread old_dirread
#include "daimos-dsh-completion.c"
#undef main
#undef dsys_open
#undef dsys_read_words
#undef dsys_dirread
#include "sixmd-bundle-corpus.h"

static unsigned int bundle_reads, metadata_opens;
static int missing_bundle, damaged_bundle, bundle_read_error, password_denied;
static kword_t passwd_data[32];
static unsigned int passwd_words;

int dsys_open(kword_t *p,unsigned int flags)
{
        int fd=0;
        if(record_eq(p,"/SYSTEM/MANUAL/COMPLETE")){
                ++metadata_opens;if(missing_bundle)return -1;fd=6;
        }else if(record_eq(p,"/CONFIG/PASSWD")){
                if(password_denied)return -1;
                fd=7;
        }else if(record_eq(p,"/DEV"))fd=5;
        else return old_open(p,flags);
        assert(!active&&flags==SYS_O_RDONLY);active=fd;++opens;pos=0U;return fd;
}
kword_t dsys_seek(int fd,kword_t off,unsigned int whence)
{
        assert(fd==6&&fd==active);
        if(whence==SYS_SEEK_END && off==0UL)pos=BUNDLE_WORDS;
        else if(whence==SYS_SEEK_SET && off<=BUNDLE_WORDS)pos=(unsigned int)off;
        else return (kword_t)-1;
        return pos;
}
int dsys_read_words(int fd,kword_t *buf,unsigned int n)
{
        unsigned int i,limit;
        const kword_t *data;
        if(fd!=6&&fd!=7)return old_read_words(fd,buf,n);
        assert(fd==active);
        if(fd==6){++bundle_reads;if(bundle_read_error)return -1;limit=BUNDLE_WORDS;data=bundle;}
        else{limit=passwd_words;data=passwd_data;}
        for(i=0U;i<n&&pos<limit;++i,++pos)buf[i]=fd==6&&damaged_bundle&&pos==0U?0UL:data[pos];
        return (int)i;
}
int dsys_dirread(int fd,struct vfs_dirent *ent)
{
        static const char *names[]={"DTC0","CTY","REG","DIR"};
        static const unsigned int types[]={VFS_TYPE_BLOCK,VFS_TYPE_CHAR,VFS_TYPE_REG,VFS_TYPE_DIR};
        struct dsh_s6 s;unsigned int i;
        if(fd!=5)return old_dirread(fd,ent);
        assert(fd==active);if(pos==4U)return 0;pack(&s,names[pos]);
        ent->name.chars=s.len;for(i=0U;i<VFS_NAME_WORDS;++i)ent->name.words[i]=s.words[i];
        ent->type=types[pos++];return 1;
}
int dsys_meminfo(struct sys_meminfo *m)
{
        m->process_slots_total=5U;m->process_slots_used=3U;return 0;
}
int dsys_procinfo(unsigned int i,struct sys_procinfo *p)
{
        if(i==1U)p->pid=12UL;else if(i==2U)p->pid=123UL;else if(i==4U)p->pid=25UL;else return -1;
        return 0;
}
static void add_passwd(const char *text)
{
        struct dsh_s6 s;unsigned int i;pack(&s,text);
        passwd_data[passwd_words++]=(1UL<<30)|s.len;
        for(i=0U;i<(s.len+5U)/6U;++i)passwd_data[passwd_words++]=s.words[i];
}
static void check_line(const char *input,const char *prefix,const char *expected,int list,unsigned int loads)
{
        struct dsh_line line,save;struct dsh_s6 word,match;unsigned int i,before=metadata_opens,opened=opens;int rc;
        dsh_line_clear(&line);line.len=(unsigned int)strlen(input);assert(line.len<=DSH_LINE_MAX_CHARS);
        for(i=0U;i<line.len;++i)line.words[i/6U]|=(kword_t)(input[i]-040)<<(30U-6U*(i%6U));
        save=line;output_len=0U;output[0]=0;rc=dsh_complete_line(&line,&word,list?0:&match);
        if(rc!=(expected!=0) || (rc&&(!dsh_s6_eq_text(&word,prefix)||
            (list?strcmp(output,expected)!=0:!dsh_s6_eq_text(&match,expected))))) {
                fprintf(stderr,"case failed: %s prefix %s expected %s rc=%d\n",input,prefix,expected?expected:"(none)",rc);abort();
        }
        assert(!memcmp(&line,&save,sizeof(line))&&!active&&opens==closes&&opens-opened<=2U);
        assert(metadata_opens-before==loads);
}
#define C(i,p,e,n) check_line(i,p,e,0,n)
#define L(i,p,e,n) check_line(i,p,e,1,n)
int main(void)
{
        assert(legacy_main()==0);
        add_passwd("ROOT::0:0:/:/SYSTEM/EXEC/DSH");add_passwd("ROMAN::1:1:/:/SYSTEM/EXEC/DSH");
        C("ECH","ECH","ECHO",0);C("  ECH","ECH","ECHO",0);
        C("ECHO X; ECH","ECH","ECHO",0);C("ECHO $?; ECH","ECH","ECHO",0);
        C("ECHO A ! ECH","ECH","ECHO",0);C("(ECH","ECH","ECHO",0);
        C("CAT ALPH","ALPH","ALPHA",1);C("/SYSTEM/EXEC/CAT ALPH","ALPH","ALPHA",1);
        C("CAT ALPHA ALPI","ALPI","ALPINE",1);
        C("CAT \"ALPH","ALPH","ALPHA",1);C("CAT \"ALPH\"","ALPH","ALPHA",1);
        C("CAT A\\LPH","ALPH","ALPHA",1);C("CAT A\\","",0,0);
        C("GREP \"A ! B\" ALPH","ALPH","ALPHA",1);
        C("GREP A\\ B ALPI","ALPI","ALPINE",1);
        C("GREP PATTERN","",0,1);C("ECHO ALPH","",0,1);
        C("CHOWN 1","",0,1);C("CHOWN 1 2 ALPH","ALPH","ALPHA",1);
        C("UNMOUNT D","D","DIR",1);C("UNMOUNT ALPH","",0,1);
        C("WHICH EC","EC","ECHO",1);C("HELP EC","EC","ECHO",1);
        C("KILL 2","2","25",1);L("KILL 12","12","12\r\n123\r\n",1);
        C("FSCK.DTFS /DEV/DT","/DEV/DT","/DEV/DTC0",1);
        C("FSCK.DTFS /DEV/R","",0,1);
        C("MKFS.DTFS -","-","-S",1);
        C("MKFS.DTFS -S 1","",0,1);
        C("MKFS.DTFS -S 1 /DEV/DT","/DEV/DT","/DEV/DTC0",1);
        C("DARC -O ALPH","ALPH","ALPHA",1);
        C("DARC -O ALPHA -","",0,1);
        C("SED -","-","-",1);L("SED -","-","-N\r\n-E\r\n-F\r\n",1);
        C("SED -N -","",0,1);
        C("OBJDUMP ALPHA -T","-T","-T",1);
        C("RM -R -F -","-","-",1);L("RM -","-","-R\r\n-F\r\n--\r\n",1);
        C("RM -- ALPH","ALPH","ALPHA",1);
        C("XARGS -N 2 EC","EC","ECHO",1);C("XARGS -N 2 ECHO ALPH","",0,1);
        C("CP ALPHA > ALPI","ALPI","ALPINE",0);
        C("CP > ALPHA ALPI","ALPI","ALPINE",1);
        C("CP ALPHA 2>&1 ALPI","ALPI","ALPINE",1);
        C("ECHO ALPHA 2> ALPI","ALPI","ALPINE",0);
        C("ECHO ALPHA 2>> ALPI","ALPI","ALPINE",0);
        C("CP ALPHA 1>&2 ALPI","ALPI","ALPINE",1);
        C("CAT << ALPH","",0,0);C("CAT # ALPH","",0,0);
        C("CAT $VAR","",0,0);C("CAT $(ECH","",0,0);
        C("CAT A* ALPH","ALPH","ALPHA",1);
        C("CAT [!ECH","",0,0);C("CAT [!X] ALPH","ALPH","ALPHA",1);
        C("UNKNOWN ALPH","ALPH","ALPHA",1);
        C("HEAD ALPH","ALPH","ALPHA",1);
        C("USERDEMO ROM","ROM","ROMAN",1);
        /* Exercise packed basename slicing at every SIXBIT alignment. */
        C("/USERDEMO ROM","ROM","ROMAN",1);
        C("A/USERDEMO ROM","ROM","ROMAN",1);
        C("AB/USERDEMO ROM","ROM","ROMAN",1);
        C("ABC/USERDEMO ROM","ROM","ROMAN",1);
        C("ABCD/USERDEMO ROM","ROM","ROMAN",1);
        C("ABCDE/USERDEMO ROM","ROM","ROMAN",1);
        C("/A/B/USERDEMO ROM","ROM","ROMAN",1);
        password_denied=1;C("USERDEMO ROM","",0,1);password_denied=0;
        missing_bundle=1;C("ECHO ALPH","ALPH","ALPHA",1);missing_bundle=0;
        damaged_bundle=1;C("ECHO ALPH","ALPH","ALPHA",1);damaged_bundle=0;
        bundle_read_error=1;C("ECHO ALPH","ALPH","ALPHA",1);bundle_read_error=0;
        C("CAT ","","",1);L("CAT ALP","ALP","ALPHA\r\nALPINE\r\n",1);
        assert(bundle_reads!=0U);puts("DSH semantic context: all cases and exact FD ownership PASS");return 0;
}
