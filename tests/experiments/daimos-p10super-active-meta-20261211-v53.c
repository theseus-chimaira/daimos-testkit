/* Include the unchanged or experimental linker so its private helpers
 * can be exercised with the existing V53 DOBJ I/O fixture. */
#define main dobj_fixture_main_v53
#include "daimos-p10super-active-native-20261211-v53.c"
#undef main
#define main native_linker_main_v53
#include V53_LINKER_SOURCE
#undef main

static struct nl_def definitions_v53[512];
static struct nl_object objects_v53[65];
static char arena_v53[32768];
static kword_t local_v53[1];
static char local_names_v53[8];

/* No allocation or file operations are needed by the focused tests. */
void *realloc(void *old, unsigned int size)
{
        (void)old;
        (void)size;
        return 0;
}
int dsys_open(kword_t *p, unsigned int f) { (void)p; (void)f; return -1; }
int dsys_close(int fd) { (void)fd; return 0; }
int dsys_unlink(kword_t *p) { (void)p; return -1; }
int u_s6_eq(const kword_t *s, const char *t) { (void)s; (void)t; return 0; }
int u_put_s6(int fd, const kword_t *s) { (void)fd; (void)s; return -1; }
int u_crlf(int fd) { (void)fd; return -1; }
int u_text_sink_attach(int fd) { (void)fd; return -1; }
int u_text_sink_detach(void) { return -1; }

int main(void)
{
        struct nd_symbol s;
        struct add_def_ctx ctx;
        struct nd_reloc r;
        unsigned int i;
        kword_t addr, word;
        int relative;
        if (sizeof(struct nl_def) != V53_DEF_WORDS * sizeof(kword_t))
                return 1;
        nl_defs = definitions_v53;
        nl_def_cap = 512U;
        nl_def_names = arena_v53;
        nl_def_name_cap = 32768U;
        nl_def_name_used = 32704U;
        nl_objects = objects_v53;
        nl_object_count = 65U;
        nl_image_base = 020UL;
        objects_v53[64].text_base = 0100UL;
        objects_v53[64].data_base = 0200UL;
        objects_v53[64].bss_base = 0300UL;
        ctx.object = 64U;
        s.kind = ND_SYM_DEF;
        for (i = 0; i < 8U; ++i) {
                s.name[0] = (char)('A'+i);
                s.name[1] = 0;
                s.sec = i;
                s.value = 3UL;
                if (add_def_symbol(i,&s,&ctx) != 0 || find_def(s.name) != (int)i || !nd_streq(def_name(i),s.name))
                        return 2;
                if (i <= ND_SEC_BSS) {
                        if (def_address(i,&addr,&relative) != 0 ||
                            addr != (i == 0 ? 3UL : 020UL + (kword_t)i*0100UL + 3UL) || relative != (i != 0))
                                return 3;
                } else if (def_address(i,&addr,&relative) != -1)
                        return 4;
        }
        nd_strcpy(s.name,"FULL");
        s.sec = ND_SEC_ABS;
        s.value = 0777777777776UL;
        if (add_def_symbol(8,&s,&ctx) != 0 || def_address(8,&addr,&relative) != -1)
                return 5;
        nl_local = local_v53;
        nl_local_count = 1U;
        nl_local_names = local_names_v53;
        nd_strcpy(local_names_v53,"FULL");
        local_v53[0] = ND_SYM_UNDEF;
        r.type = ND_RELOC_WORD36;
        r.target_sec = ND_SEC_ABS;
        r.symbol = 1UL;
        r.addend = 3UL;
        word = 0UL;
        if (apply_reloc(0,&r,0,&word,-1,0) != 0 || word != 1UL)
                return 6;
        if (add_def_symbol(9,&s,&ctx) != -1)
                return 7;
        nl_def_count = NL_MAX_DEFS;
        nd_strcpy(s.name,"EXCESS");
        if (add_def_symbol(10,&s,&ctx) != -1)
                return 8;
        return 0;
}
