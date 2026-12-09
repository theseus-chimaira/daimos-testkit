/* TEST FIXTURE ONLY. Relocate a seven-block file to seven nonadjacent
 * single-block extents, with a second file blocking the next block.
 * Run only on a fresh stopped disposable D6FS image verified by d6fsck.
 * Reuse the production checker for mapping, decoding and map writes.
 */
#define main d6fsck_main
#include "d6fsck.c"
#undef main

static unsigned index_arg(const char *arg,unsigned max)
{
        char *end;unsigned long n=strtoul(arg,&end,10);
        if(!*arg || *end || n>=max) die("invalid FCB index");
        return (unsigned)n;
}

int main(int argc,char **argv)
{
        unsigned sa,sb,i,j,b,seed,blocker,base=0,old,oldblock;
        int verify_final;
        uint64_t ba[BLOCK_WORDS],bb[BLOCK_WORDS],buf[BLOCK_WORDS];
        uint64_t *fcbs,*map,*summary,*f,*g;
        struct super_info ai,bi,*s;
        struct fcb_info fi,gi;
        if(argc!=5 || (strcmp(argv[1],"--disposable-test-image") && strcmp(argv[1],"--verify-final")))
                die("usage: d6fs-fragment-record-v183 --disposable-test-image|--verify-final diskdir seed-fcb blocker-fcb");
        verify_final=!strcmp(argv[1],"--verify-final");
        repair_mode=!verify_final;
        open_members(argv[2],4,&sa,&sb);
        if(read_logical(sa,ba) || read_logical(sb,bb) ||
           super_decode(ba,total_blocks(),&ai) || super_decode(bb,total_blocks(),&bi)) die("superblock");
        s=sequence_newer(bi.sequence,ai.sequence)?&bi:&ai;
        if(s->state!=0U) die("fixture must be CLEAN");
        seed=index_arg(argv[3],s->fcb_count);blocker=index_arg(argv[4],s->fcb_count);
        if(seed==blocker) die("same FCB");
        fcbs=calloc((size_t)s->fcb_count*FCB_WORDS,sizeof(*fcbs));
        map=calloc((size_t)s->freemap_blocks*BLOCK_WORDS,sizeof(*map));
        summary=calloc((size_t)s->summary_blocks*BLOCK_WORDS,sizeof(*summary));
        if(!fcbs || !map || !summary) die("out of memory");
        for(b=0;b*BLOCK_WORDS<s->fcb_count*FCB_WORDS;++b) {
                if(read_logical(s->fcb_start+b,buf)) die("read FCB table");
                for(j=0;j<BLOCK_WORDS && b*BLOCK_WORDS+j<s->fcb_count*FCB_WORDS;++j)
                        fcbs[b*BLOCK_WORDS+j]=buf[j];
        }
        for(b=0;b<s->freemap_blocks;++b)
                if(read_logical(s->freemap_start+b,map+(size_t)b*BLOCK_WORDS)) die("read map");
        f=fcbs+seed*FCB_WORDS;g=fcbs+blocker*FCB_WORDS;
        if(verify_final) {
                if(fcb_decode(f,s->total,s->fcb_count,&fi) || fi.type!=D6FS_TYPE_REG ||
                   fi.extents!=7U || fi.size!=927U || f[5] || g[0]) die("final FCB layout");
                for(i=0;i<7U;++i) {
                        b=(unsigned)(f[6+i]>>EXTENT_LOW_BITS);
                        if((f[6+i]&EXTENT_LOW_MASK)!=(i==6U?1U:0U) || !get_bit(map,b) ||
                           (i==6U && !get_bit(map,b+1U))) die("final extent length or map");
                }
                puts("Final FCB: seven extents, last length two blocks, blocker FCB released");
                free(fcbs);free(map);free(summary);return 0;
        }
        if(fcb_decode(f,s->total,s->fcb_count,&fi) || fcb_decode(g,s->total,s->fcb_count,&gi) ||
           fi.type!=D6FS_TYPE_REG || gi.type!=D6FS_TYPE_REG || fi.extents!=1U || gi.extents!=1U ||
           fi.size!=892U || gi.size!=1U || f[5] || g[5] ||
           (f[6]&EXTENT_LOW_MASK)!=6U || (g[6]&EXTENT_LOW_MASK)) die("unexpected seed layout");
        old=(unsigned)(f[6]>>EXTENT_LOW_BITS);oldblock=(unsigned)(g[6]>>EXTENT_LOW_BITS);
        for(i=0;i<7U;++i) {
                if(!get_bit(map,old+i) || read_logical(old+i,buf) || buf[0]!=0123456700000ULL+i*128U)
                        die("seed marker or map mismatch");
        }
        if(!get_bit(map,oldblock) || read_logical(oldblock,buf) || buf[0]!=0765432101234ULL) die("blocker marker");
        for(b=s->summary_start+s->summary_blocks;b+13U<s->total;++b) {
                for(j=0;j<14U && !get_bit(map,b+j);++j) {}
                if(j==14U) {base=b;break;}
        }
        if(!base) die("no fourteen-block free run");
        for(i=0;i<7U;++i) {
                b=base+2U*i;
                if(read_logical(old+i,buf) || write_logical(b,buf)) die("relocate data");
                f[6+i]=(uint64_t)b<<EXTENT_LOW_BITS;
                set_bit(map,b,1);set_bit(map,old+i,0);
        }
        f[0]=(f[0]&~(017ULL<<4))|(7ULL<<4);
        if(read_logical(oldblock,buf) || write_logical(base+13U,buf)) die("relocate blocker");
        g[6]=(uint64_t)(base+13U)<<EXTENT_LOW_BITS;
        set_bit(map,base+13U,1);set_bit(map,oldblock,0);
        if(fcb_decode(f,s->total,s->fcb_count,&fi) || fi.extents!=7U || fcb_decode(g,s->total,s->fcb_count,&gi)) die("new extent decode");
        rebuild_summary(s,map,summary);
        if(write_fcb_table(s,fcbs) || write_map_blocks(s->freemap_start,s->freemap_blocks,map) ||
           write_map_blocks(s->summary_start,s->summary_blocks,summary)) die("fixture metadata write");
        printf("seed FCB %u: seven single-block extents, first=%u last=%u; blocker FCB %u: block=%u\n",
               seed,base,base+12U,blocker,base+13U);
        free(fcbs);free(map);free(summary);
        return 0;
}
