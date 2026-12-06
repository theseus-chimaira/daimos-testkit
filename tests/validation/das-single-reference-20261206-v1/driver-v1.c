/* Compile the actual native source, with monitor veneers mocked separately. */
#define DAS_NATIVE 1
#define DAS_NO_MAIN 1
#if defined(TEST_PHASE1)
#define DAS_NATIVE_PHASE1_ONLY 1
#elif defined(TEST_PHASE2)
#define DAS_NATIVE_PHASE2_ONLY 1
#endif
#include "das.c"

int main(int argc, char **argv)
{
    static kword_t packed[SYS_RUN_ARG_MAX][DAS_NATIVE_PATH_WORDS];
    static kword_t *args[SYS_RUN_ARG_MAX];
    int i;
    if (argc < 1 || argc > (int)SYS_RUN_ARG_MAX)
        return 2;
    if (das_native_pack_path("DAS", packed[0]) != 0)
        return 2;
    args[0] = packed[0];
    for (i = 1; i < argc; i++) {
        if (das_native_pack_path(argv[i], packed[i]) != 0)
            return 2;
        args[i] = packed[i];
    }
    return das_native_main(argc, args);
}
