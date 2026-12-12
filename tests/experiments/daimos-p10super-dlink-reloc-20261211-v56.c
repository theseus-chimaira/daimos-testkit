/* Exercise the actual native linker writer with in-memory DOBJ/DXR I/O.
 * The allocation stub records exact character-unit requests and failures.
 */
#define main native_linker_main_v54
#include V56_LINKER_SOURCE
#undef main

kword_t __test_exit;
static kword_t input_v54[52], output_v54[160];
static kword_t bitmap_v54[NL_MAX_RELMAP_WORDS];
static struct nl_object object_v54;
static kword_t outpath_v54[U_PATH_WORDS];
static unsigned int pos_v54[3], opened_v54[3], written_v54;
static unsigned int allocation_v54, alloc_calls_v54, fail_alloc_v54;
static unsigned int output_opens_v54, fail_write_v55;

void *realloc(void *old, unsigned int size)
{
        (void)old;
        (void)size;
        return 0;
}
void *calloc(unsigned int count, unsigned int size)
{
        unsigned int i;
        ++alloc_calls_v54;
        allocation_v54 = count;
        if (fail_alloc_v54 || size != sizeof(kword_t) || count > NL_MAX_RELMAP_WORDS)
                return 0;
        for (i = 0; i < count; ++i)
                bitmap_v54[i] = 0UL;
        return bitmap_v54;
}
int dsys_open(kword_t *p, unsigned int f)
{
        unsigned int i;
        (void)f;
        if (p[0] == 2UL) {
                ++output_opens_v54;
                written_v54 = 0;
                i = 1U;
        } else if (p[0] == 1UL) {
                i = opened_v54[0] ? 2U : 0U;
        } else return -1;
        if (opened_v54[i]) return -1;
        opened_v54[i] = 1;
        pos_v54[i] = 0;
        return (int)i + 7;
}
int dsys_close(int fd)
{
        if (fd < 7 || fd > 9 || !opened_v54[fd-7]) return -1;
        opened_v54[fd-7] = 0;
        return 0;
}
int dsys_unlink(kword_t *p) { (void)p; written_v54=0; return 0; }
int dsys_read_words(int fd, kword_t *dst, unsigned int n)
{
        unsigned int i, k;
        if (fd != 7 && fd != 9) return -1;
        k = (unsigned int)(fd-7);
        if (!opened_v54[k]) return -1;
        if (n > 52U-pos_v54[k]) n=52U-pos_v54[k];
        for (i=0;i<n;++i) dst[i]=input_v54[pos_v54[k]++];
        return (int)n;
}
kword_t dsys_seek(int fd,kword_t off,unsigned int whence)
{
        (void)whence;
        if (fd<7 || fd>9 || !opened_v54[fd-7] || off>(fd==8?160UL:52UL))
                return (kword_t)-1;
        pos_v54[fd-7]=(unsigned int)off;
        return off;
}
int u_write_words_all(int fd,const kword_t *src,unsigned int n)
{
        unsigned int i;
        if (fd!=8 || !opened_v54[1] || n>160U-pos_v54[1] ||
            (fail_write_v55 && pos_v54[1]>=64U)) return -1;
        for (i=0;i<n;++i) output_v54[pos_v54[1]++]=src[i];
        if (pos_v54[1]>written_v54) written_v54=pos_v54[1];
        return 0;
}
int u_putc(int fd,int ch) { (void)fd; (void)ch; return 0; }
int u_puts(int fd,const char *s) { (void)fd; (void)s; return 0; }
int u_put_uint(int fd,kword_t v) { (void)fd; (void)v; return 0; }
int u_put_octal(int fd,kword_t v,unsigned int n) { (void)fd; (void)v; (void)n; return 0; }
int u_s6_eq(const kword_t *s,const char *t) { (void)s; (void)t; return 0; }
int u_put_s6(int fd,const kword_t *s) { (void)fd; (void)s; return 0; }
int u_crlf(int fd) { (void)fd; return 0; }
int u_text_sink_attach(int fd) { (void)fd; return -1; }
int u_text_sink_detach(void) { return -1; }

static int octal_v54(void)
{
        kword_t arg[2], expected, actual;
        unsigned int n,i,j,d;
        for(n=1;n<=6;++n) {
                arg[0]=n;
                for(d=0;d<8;++d) {
                        arg[1]=0;expected=0;
                        for(i=0;i<n;++i) {
                                j=(d+i)&7U;
                                arg[1]|=(kword_t)(020U+j)<<(30U-i*6U);
                                expected=(expected<<3)|j;
                        }
                        if(parse_octal(arg,&actual)!=0 || actual!=expected) return 1;
                }
        }
        arg[0]=6;arg[1]=nd_magic("777777");
        if(parse_octal(arg,&actual)!=0 || actual!=0777777UL) return 2;
        arg[1]=nd_magic("777778");actual=42;
        if(parse_octal(arg,&actual)!=-1 || actual!=42UL) return 3;
        arg[0]=0;if(parse_octal(arg,&actual)!=-1) return 4;
        arg[0]=7;if(parse_octal(arg,&actual)!=-1) return 5;
        return 0;
}

/* Reference predicate extracted verbatim from the V54 source. */
#include V56_REFERENCE_PREDICATE

/* Exercise accepted and refused relocation forms using the real linker. */
static int relocation_v56(void)
{
        static const int adds[] = {-0400000, -0100, -1, 0, 1, 0777777};
        static struct nl_def def;
        static char name[] = "VALUE";
        static kword_t local[1];
        struct nd_reloc r;
        unsigned int base, type, sec, j, bit;
        kword_t word, target, expected, insn, original;
        int sum, relative, valid, rc;
        nl_defs = &def;
        nl_def_count = 1U;
        nl_def_names = name;
        nl_local = local;
        nl_local_count = 1U;
        nl_local_names = name;
        local[0] = ND_SYM_UNDEF;
        nl_relax = 0;
        nl_relmap = bitmap_v54;
        def.object = 0U;
        def.value = 3UL;
        r.loc_sec = ND_SEC_TEXT;
        r.offset = 0UL;
        r.symbol = 1UL;
        original = 0123456654321UL;
        for (base = 0; base < 2; ++base) {
                nl_image_base = base ? 020UL : 0UL;
                if (layout() != 0) return 21;
                for (sec = 0; sec < 8; ++sec) {
                        def.meta = (kword_t)sec << 15;
                        r.target_sec = sec;
                        for (type = 0; type < 7; ++type) {
                                r.type = type;
                                for (j = 0; j < sizeof(adds)/sizeof(adds[0]); ++j) {
                                        r.addend = (kword_t)adds[j];
                                        bitmap_v54[0] = 0;
                                        word = original;
                                        target = nl_image_base;
                                        if (sec == ND_SEC_DATA) target += 37UL;
                                        if (sec == ND_SEC_BSS) target += 38UL;
                                        valid = type >= 1U && type <= 4U;
                                        if (type & 1U) {
                                                valid = valid && sec >= 1U && sec <= 3U;
                                                relative = !base;
                                        } else {
                                                valid = valid && sec <= 3U;
                                                target = sec == 0U ? 3UL : target + 3UL;
                                                relative = !base && sec != 0U;
                                        }
                                        sum = (int)target + adds[j];
                                        valid = valid && sum <= (int)NL_HALF_MASK &&
                                            (sum >= 0 || (type <= 2U && adds[j] < 0 && sum >= -(int)NL_HALF_MASK)) &&
                                            (type <= 2U || !relative);
                                        rc = apply_reloc(0,&r,0,&word,-1,0);
                                        if (!valid) {
                                                if (rc != -1 || word != original || bitmap_v54[0]) return 22;
                                                continue;
                                        }
                                        expected = type > 2U ? nd_halves((kword_t)sum,nd_rh(original)) :
                                            nd_halves(nd_lh(original),(kword_t)sum);
                                        if (rc != 0 || word != expected || bitmap_v54[0] !=
                                            (relative && type <= 2U ? (1UL<<35) : 0UL)) return 23;
                                }
                        }
                }
        }
        r.type = ND_RELOC_WORD36;
        r.target_sec = ND_SEC_ABS;
        def.meta = 0;
        def.value = 0777777777776UL;
        r.addend = 3UL;
        word = 0;
        if (apply_reloc(0,&r,0,&word,-1,0) != 0 || word != 1UL) return 24;
        r.target_sec = ND_SEC_DATA;
        r.symbol = 1UL;
        if (apply_reloc(0,&r,0,&word,-1,0) != 0 || word != 37UL+020UL+4UL) return 25;
        nl_image_base = 0;
        if (apply_reloc(0,&r,0,&word,-1,0) != -1) return 26;
        r.type = ND_RELOC_SYMBOL_RH18;
        r.symbol = 0;
        r.addend = 0;
        if (apply_reloc(0,&r,0,&word,-1,0) != -1) return 27;
        r.symbol = 2;
        if (apply_reloc(0,&r,0,&word,-1,0) != -1) return 28;
        insn = 0260740000000UL;
        if (!direct_veneer_call(ND_SEC_TEXT,ND_RELOC_SYMBOL_RH18,0,0,insn)) return 29;
        for (bit=0;bit<36;++bit)
                if (direct_veneer_call(ND_SEC_TEXT,ND_RELOC_SYMBOL_RH18,0,0,insn^(1UL<<bit))) return 30;
        if (direct_veneer_call(ND_SEC_DATA,ND_RELOC_SYMBOL_RH18,0,0,insn) ||
            direct_veneer_call(ND_SEC_TEXT,ND_RELOC_SYMBOL_LH18,0,0,insn) ||
            direct_veneer_call(ND_SEC_TEXT,ND_RELOC_SYMBOL_RH18,0,1,insn)) return 31;
        local[0] = ND_SYM_DEF;
        if (direct_veneer_call(ND_SEC_TEXT,ND_RELOC_SYMBOL_RH18,0,0,insn)) return 32;
        return 0;
}

int main(void)
{
        unsigned int i;
        int rc;
        rc=octal_v54();if(rc) return rc;
        for(i=0;i<01000U;++i)
                if(opcode_writes_ea(i)!=reference_opcode_v55(i)) return 12;
        if(nd_halves(0777777777777UL,0777777777777UL)!=0777777777777UL ||
            nd_halves(01000000UL,01000000UL)!=0UL) return 13;
        input_v54[0]=nd_magic("DOBJ1 ");
        input_v54[1]=nd_halves(37UL,1UL);
        input_v54[2]=0;
        input_v54[3]=3UL<<18;
        input_v54[4]=0;
        for(i=5;i<42;++i) input_v54[i]=0201040000000UL;
        input_v54[42]=0;
        input_v54[43]=(1UL<<33)|(1UL<<30)|(1UL<<27)|35UL;
        input_v54[44]=0;input_v54[45]=1;
        input_v54[46]=(1UL<<33)|(1UL<<30)|(1UL<<27)|36UL;
        input_v54[47]=0;input_v54[48]=2;
        input_v54[49]=(2UL<<33)|(1UL<<30)|(2UL<<27);
        input_v54[50]=0;input_v54[51]=0;
        object_v54.path[0]=1;outpath_v54[0]=2;
        opened_v54[0]=1;
        if(nd_obj_parse(7,0,&object_v54.obj)!=0 || dsys_close(7)!=0) return 6;
        nl_objects=&object_v54;nl_object_count=1;nl_image_base=0;
        if(layout()!=0 || write_dxr(outpath_v54,0,0,0)!=0) return 7;
        if(written_v54!=43U || nd_lh(output_v54[1])!=38UL ||
            nd_rh(output_v54[38])!=1UL || nd_rh(output_v54[39])!=2UL ||
            output_v54[40]!=37UL || output_v54[41]!=1UL ||
            output_v54[42]!=((1UL<<35)|(1UL<<34))) return 8;
#if V54_DYNAMIC
        if(alloc_calls_v54!=1U || allocation_v54!=2U) return 9;
#else
        if(alloc_calls_v54!=0U) return 9;
#endif
        nl_image_base=020UL;
#if V55_FIXED
        fail_alloc_v54=1;
#endif
        if(layout()!=0 || write_dxr(outpath_v54,0,0,0)!=0 ||
            nd_rh(output_v54[38])!=021UL || nd_rh(output_v54[39])!=022UL ||
            output_v54[40]!=37UL+020UL || output_v54[41]!=0UL || output_v54[42]!=0UL)
                return 10;
#if V54_DYNAMIC
#if V55_FIXED
        if(alloc_calls_v54!=1U) return 14;
        if(dsys_open(outpath_v54,0)!=8) return 15;
        if(write_zero_map_v55(8,130UL)!=0 || written_v54!=130U) return 16;
        for(i=0;i<130U;++i) if(output_v54[i]!=0UL) return 17;
        if(dsys_seek(8,0UL,0)!=0UL) return 18;
        fail_write_v55=1;
        if(write_zero_map_v55(8,130UL)!=-1 || pos_v54[1]!=64U) return 19;
        fail_write_v55=0;
        if(dsys_close(8)!=0) return 20;
#else
        if(alloc_calls_v54!=2U) return 14;
#endif
        nl_image_base=0UL;
        fail_alloc_v54=1;i=output_opens_v54;
        if(write_dxr(outpath_v54,0,0,0)!=-1 || output_opens_v54!=i) return 11;
#endif
        return relocation_v56();
}
