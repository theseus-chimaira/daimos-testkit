/* All builtin names must have exactly the old classification. */
#include <stdio.h>
#include "dsh.h"
#include "builtin-v224.h"

static int classify(const char *text)
{
        struct dsh_s6 name;
        dsh_s6_clear(&name);
        while (*text != 0)
                if (dsh_s6_append(&name, *text++) != 0)
                        return -2;
        return dsh_builtin_id(&name);
}

int main(void)
{
        static const struct { const char *name; int id; } cases[] = {
                { "EXIT", DSH_BI_EXIT }, { "CD", DSH_BI_CD },
                { "SET", DSH_BI_NONE }, { "UNSET", DSH_BI_UNSET },
                { "EXPORT", DSH_BI_EXPORT }, { "UMASK", DSH_BI_UMASK },
                { "SHIFT", DSH_BI_SHIFT }, { "READ", DSH_BI_READ },
                { "SOURCE", DSH_BI_SOURCE }, { ".", DSH_BI_DOT },
                { "RETURN", DSH_BI_RETURN }, { "JOBS", DSH_BI_JOBS },
                { "WAIT", DSH_BI_WAIT }, { "FG", DSH_BI_FG },
                { "BG", DSH_BI_BG }, { "ALIAS", DSH_BI_ALIAS },
                { "UNALIAS", DSH_BI_UNALIAS },
                { "EXEC", DSH_BI_EXEC }, { "EXECX", DSH_BI_NONE },
                { "LOCAL", DSH_BI_LOCAL }, { "LOCA", DSH_BI_NONE },
                { "TRAP", DSH_BI_TRAP }, { "TRA", DSH_BI_NONE },
                { "BREAK", DSH_BI_BREAK }, { "CONTINUE", DSH_BI_CONTINUE },
                { "CONTINU", DSH_BI_NONE }, { "BREA", DSH_BI_NONE },
                { "GETOPTS", DSH_BI_GETOPTS }, { "GETOPT", DSH_BI_NONE },
                { "COMMAND", DSH_BI_COMMAND }, { "WHENCE", DSH_BI_WHENCE },
                { "COMMAN", DSH_BI_NONE }, { "WHENC", DSH_BI_NONE },
                { "", DSH_BI_NONE }, { "ECHO", DSH_BI_NONE },
                { "/CD", DSH_BI_NONE }, { "CDX", DSH_BI_NONE },
                { "CD ", DSH_BI_NONE }, { "UNALIA", DSH_BI_NONE },
                { "UNALIASX", DSH_BI_NONE }, { "..", DSH_BI_NONE },
                { "SET=VALUE", DSH_BI_NONE }
        };
        unsigned int i,j,k,checks=0;
        struct dsh_s6 name;
        static const unsigned int masks[]={0,0,2,2,0,1,2,15,15,15,
            15,15,15,15,4,15,15,4,15,3,15,15,15,15};
        for(i=0;i<24U;++i)
                if(dsh_snapshot_sections_v195((int)i)!=masks[i]) return 2;
        if(dsh_snapshot_sections_v195(-1)!=15U ||
            dsh_snapshot_sections_v195(24)!=15U) return 3;
        for (i=0;i<sizeof(cases)/sizeof(cases[0]);++i) {
                if(classify(cases[i].name)!=cases[i].id) return 1;
                dsh_s6_clear(&name);
                for(j=0;cases[i].name[j];++j)
                        if(dsh_s6_append(&name,cases[i].name[j])) return 4;
                /* Dirty padding must not change the result. */
                if(name.len && name.len%6U) {
                        unsigned int sh=(6U-name.len%6U)*6U;
                        name.words[name.len/6U]|=(1UL<<sh)-1UL;
                }
                if(dsh_builtin_id(&name)!=dsh_builtin_id_reference_v224(&name))
                        return 5;
                ++checks;
                for(j=0;j<name.len;++j) {
                        for(k=0;k<64U;++k) {
                                struct dsh_s6 word=name;
                                unsigned int sh=30U-(j%6U)*6U;
                                word.words[j/6U]=(word.words[j/6U]&~(077UL<<sh))|
                                    ((kword_t)k<<sh);
                                if(dsh_builtin_id(&word)!=dsh_builtin_id_reference_v224(&word))
                                        return 6;
                                ++checks;
                        }
                }
        }
        printf("V224: %u exact/dirty-padding/mutated name cases, 26 masks PASS\n",checks);
        return 0;
}
