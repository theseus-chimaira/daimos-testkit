/* Host differential entry with counted native environment records. */
#define DAS_NATIVE 1
#define DAS_NO_MAIN 1
#include "das.c"

extern char *getenv(const char *);

int main(int argc, char **argv)
{
    static kword_t packed[SYS_RUN_ARG_MAX][DAS_NATIVE_PATH_WORDS];
    static kword_t *args[SYS_RUN_ARG_MAX];
    static kword_t env[DAS_NATIVE_PATH_WORDS];
    static kword_t *envp[2];
    char text[SYS_RUN_ARG_MAX_CHARS+1U];
    const char *value = getenv("DAS_SCRATCH");
    int i;

    if (argc < 1 || argc > (int)SYS_RUN_ARG_MAX)
        return 2;
    if (das_native_pack_path("DAS", packed[0]) != 0)
        return 2;
    args[0] = packed[0];
    for (i = 1; i < argc; ++i) {
        if (das_native_pack_path(argv[i], packed[i]) != 0)
            return 2;
        args[i] = packed[i];
    }
    if (value) {
        if (strlen(value) + 12U >= sizeof(text))
            return 2;
        memcpy(text, "DAS_SCRATCH=", 12U);
        strcopy(text+12U, value, sizeof(text)-12U);
        if (das_native_pack_path(text, env) != 0)
            return 2;
        envp[0] = env;
    }
    return assemble_staged_v2(argc, args, envp);
}
