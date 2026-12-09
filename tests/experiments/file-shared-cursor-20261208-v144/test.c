/* Native PDP-6 tests of the private FILE cursor design. No host model. */
#include "file.h"
#include "mm.h"
#define SHARE 0400000U
#define SHARED_META 000040000000UL
extern struct file *file_table;
extern kword_t file_test_read_node,file_test_read_off,file_test_write_off;
extern int file_close_all_at_v865(struct file *);
extern void file_commit_refs_v142(struct file *);
extern int file_baseline(void);
static kword_t cell[3];
static unsigned int allocated,alloc_fail,free_fail,wait_action,wakes;
kword_t file_test_sync_fail,file_test_stat_fail;
kword_t daimos_file_pdp6_result;

/* Deterministic owner/refusal injection. The actual FILE implementation
 * is assembled from the live source plus private candidate patch. */
int mm_alloc(kword_t n,unsigned int type,unsigned int owner,
    unsigned int preference,kword_t *base)
{
        if(n!=3 || type!=3 || owner!=015 || preference || allocated)
                return -4;
        if(alloc_fail) return -1;
        allocated=1;
        *base=(kword_t)(unsigned long)cell;
        return 0;
}
int mm_free(kword_t base,unsigned int type,unsigned int owner)
{
        if(!allocated || base!=(kword_t)(unsigned long)cell || type!=3 || owner!=015)
                return -4;
        if(free_fail) return -5;
        allocated=0;
        return 0;
}
int proc_wait_event_intr(kword_t *event)
{
        if(event!=cell+2 || *event || wait_action==2) return -1;
        if(wait_action!=1) return -1;
        /* A different process finishes a transfer while this waits. */
        cell[0]=0200;
        cell[2]=(kword_t)-1;
        return 0;
}
void proc_wakeup_event(kword_t *event)
{
        if(event==cell+2 && *event) ++wakes;
}
void pipe_add_refs(struct file *table) {(void)table;}

static struct file parent[FILE_NFILE+3],child[FILE_NFILE+3];
static kword_t buf[4];
int daimos_file_pdp6_test(void)
{
        struct file *p=parent+1,*c=child+1;
        vnode_t node=VFS_NODE(4U,VFS_MOUNT_KIND(25U,1U),0123456U);
        kword_t old=012345670123UL;
        int rc;
        rc=file_baseline(); if(rc) return 0100+rc;
        file_table=p;
        p[0].node_meta=node|FILE_META_READ|FILE_META_WRITE|FILE_META_REGULAR;
        p[0].offset=old;
        /* Invalid non-self promotion cannot touch either descriptor. */
        if(file_dup2(0,020)!=-1 || file_dup2(0,SHARE|020)!=-1 || file_dup2(0,SHARE|1)!=-1 || allocated || p[0].offset!=old) return 1;
        alloc_fail=1;
        if(file_dup2(0,SHARE)!=-1 || allocated || p[0].offset!=old ||
            (p[0].node_meta&SHARED_META)) return 2;
        alloc_fail=0;
        if(file_dup2(0,SHARE)!=0 || !allocated || cell[0]!=old || cell[1]!=1 ||
            !cell[2] || !(p[0].node_meta&SHARED_META) || FILE_NODE(p[0].node_meta)!=node) return 3;
        if(file_dup2(0,SHARE)!=0 || cell[1]!=1 || file_dup2(0,0)!=0) return 4;
        if(file_dup(0)!=1 || file_dup2(0,2)!=2 || cell[1]!=3 ||
            p[1].offset!=p[0].offset || p[2].offset!=p[0].offset) return 5;
        if(file_write_words(1,buf,4)!=3 || file_test_write_off!=old ||
            cell[0]!=old+3 || !cell[2]) return 6;
        if(file_read_words(2,buf,4)!=2 || file_test_read_off!=old+3 ||
            file_test_read_node!=node || cell[0]!=old+5 || !cell[2]) return 7;
        if(file_seek(1,0100,0)!=0100 || file_seek(0,3,1)!=0103 || cell[0]!=0103) return 8;
        if(file_seek(1,(kword_t)-0200,1)!=(kword_t)-1 || cell[0]!=0103 || !cell[2]) return 9;
        if(file_seek(2,2,2)!=0402 || cell[0]!=0402 || !cell[2]) return 10;
        file_test_stat_fail=1;
        if(file_seek(0,1,2)!=(kword_t)-1 || cell[0]!=0402 || !cell[2]) return 11;
        file_test_stat_fail=0;
        if(file_writechar(0,'A') || cell[0]!=0403 || !cell[2]) return 12;
        if(file_readchar(1)!='B' || cell[0]!=0404 || !cell[2]) return 13;
        /* Actual lock retry uses the updated offset after the wait. */
        cell[2]=0;wait_action=1;
        if(file_write_words(2,buf,4)!=3 || file_test_write_off!=0200 ||
            cell[0]!=0203 || !cell[2]) return 14;
        cell[2]=0;wait_action=2;
        if(file_read_words(0,buf,4)!=-1 || cell[0]!=0203 || cell[2]) return 15;
        cell[2]=(kword_t)-1;wait_action=0;
        /* RUN mappings are borrowed until the commit boundary. */
        c[0]=p[0];c[2]=p[2];
        if(cell[1]!=3) return 16;
        file_commit_refs_v142(c);
        if(cell[1]!=5) return 17;
        file_table=c;
        if(file_write_words(2,buf,4)!=3 || cell[0]!=0206) return 18;
        file_table=p;
        if(file_close_all_at_v865(c) || cell[1]!=3 || c[0].node_meta ||
            c[2].node_meta || file_table!=p) return 19;
        /* Refused replacement retains target and its shared reference. */
        p[3].node_meta=node|FILE_META_READ|FILE_META_REGULAR;
        p[3].offset=7;
        file_test_sync_fail=1;
        if(file_dup2(3,1)!=-1 || cell[1]!=3 || p[1].offset!=p[0].offset) return 20;
        file_test_sync_fail=0;
        if(file_dup2(3,1)!=1 || cell[1]!=2 || p[1].offset!=7) return 21;
        if(file_close(0) || cell[1]!=1 || !allocated) return 22;
        free_fail=1;
        if(file_close(2)!=-5 || cell[1]!=1 || !p[2].node_meta || !allocated) return 23;
        free_fail=0;
        if(file_close(2) || allocated || p[2].node_meta) return 24;
        /* Same vnode, independent OPENs and unmarked DUP remain separate. */
        if(file_seek(1,3,1)!=10 || p[3].offset!=7) return 25;
        if(file_dup2(3,SHARE|3)!=3 || cell[0]!=7 || cell[1]!=1) return 26;
        if(file_close(3) || allocated || file_close(1)) return 27;
        p[0].node_meta=node|FILE_META_READ; p[0].offset=0123;
        if(file_dup2(0,SHARE)!=0 || allocated || p[0].offset!=0123) return 28;
        if(wakes<8) return 29;
        return 0;
}
