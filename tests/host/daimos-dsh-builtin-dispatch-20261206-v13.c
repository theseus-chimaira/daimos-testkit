/* All builtin names must have exactly the old classification. */
#include <stdio.h>
#include "dsh_exec.c"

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
                { "SET", DSH_BI_SET }, { "UNSET", DSH_BI_UNSET },
                { "EXPORT", DSH_BI_EXPORT }, { "UMASK", DSH_BI_UMASK },
                { "SHIFT", DSH_BI_SHIFT }, { "READ", DSH_BI_READ },
                { "SOURCE", DSH_BI_SOURCE }, { ".", DSH_BI_DOT },
                { "RETURN", DSH_BI_RETURN }, { "JOBS", DSH_BI_JOBS },
                { "WAIT", DSH_BI_WAIT }, { "FG", DSH_BI_FG },
                { "BG", DSH_BI_BG }, { "ALIAS", DSH_BI_ALIAS },
                { "UNALIAS", DSH_BI_UNALIAS },
                { "", DSH_BI_NONE }, { "ECHO", DSH_BI_NONE },
                { "/CD", DSH_BI_NONE }, { "CDX", DSH_BI_NONE },
                { "CD ", DSH_BI_NONE }, { "UNALIA", DSH_BI_NONE },
                { "UNALIASX", DSH_BI_NONE }, { "..", DSH_BI_NONE },
                { "SET=VALUE", DSH_BI_NONE }
        };
        unsigned int i;
        for (i = 0U; i < sizeof(cases) / sizeof(cases[0]); ++i)
                if (classify(cases[i].name) != cases[i].id)
                        return 1;
        puts("DSH builtin classification: 26 cases PASS");
        return 0;
}
