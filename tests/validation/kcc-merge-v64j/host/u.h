/* Host model of the DAIMOS counted SIXBIT EXEC ABI used by the driver.
 * The native fixture uses the actual DAIMOS headers instead. */
#ifndef MOCK_U_V64J
#define MOCK_U_V64J
typedef unsigned long long kword_t;
#define SYS_RUN_ARG_MAX 16U
#define SYS_RUN_ARG_MAX_CHARS 102U
#define SYS_EXEC_V1_FIXED_WORDS 3U
#define SYS_EXEC_VERSION_1 1U
#define U_PATH_WORDS 18U
#define SYS_RUN_HEADER(v,n) (((kword_t)(v)<<18)|(n))
struct sys_exec_v1 { kword_t version_words, argc, envc; };
int u_s6_pack(kword_t *, unsigned int, const char *);
int dsys_getpid(void);
int dsys_unlink(kword_t *);
int dsys_exec(struct sys_exec_v1 *);
#endif
