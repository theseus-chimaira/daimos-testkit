/* Native field writes must use physical word offsets, not C storage
 * units. Exercise constants and variable values with full-word guards. */
#define NOINLINE __attribute__((noinline))
#define WORD_MASK 0777777777777UL
#define SENTINEL 0123456701234UL
#define FIELD_CASE(N) \
struct field_##N { \
        unsigned long before[N]; \
        unsigned int tty : 1; \
        unsigned int interactive : 1; \
        unsigned int exit_requested : 1; \
        unsigned int exit_status : 8; \
        unsigned int return_requested : 1; \
        unsigned int return_status : 8; \
        unsigned int depth : 2; \
        unsigned int recent : 1; \
        unsigned int remainder : 13; \
        unsigned long after; \
}; \
static NOINLINE void clear_##N(struct field_##N *p) \
{ p->exit_requested = 0; p->return_requested = 0; } \
static NOINLINE void set_##N(struct field_##N *p) \
{ p->exit_requested = 1; p->return_requested = 1; } \
static NOINLINE void variable_##N(struct field_##N *p, unsigned int v) \
{ p->exit_requested = v; p->return_requested = v; } \
static NOINLINE void volatile_clear_##N(volatile struct field_##N *p) \
{ p->exit_requested = 0; p->return_requested = 0; } \
static NOINLINE int check_##N(void) \
{ \
        union { struct field_##N s; unsigned long w[N+2]; } u; \
        unsigned int i; \
        typedef char layout_check[(sizeof(struct field_##N) == (N+2)*sizeof(unsigned long)) ? 1 : -1]; \
        unsigned long mask = (1UL << 33) | (1UL << 24); \
        for (i = 0; i < N+2; ++i) u.w[i] = SENTINEL; \
        u.w[N] = WORD_MASK; \
        clear_##N(&u.s); \
        if (u.w[N] != (WORD_MASK & ~mask)) return 1; \
        for (i=0;i<N;++i) if(u.w[i]!=SENTINEL) return 2; \
        if (u.w[N+1]!=SENTINEL) return 3; \
        set_##N(&u.s); \
        if (u.w[N]!=WORD_MASK) return 4; \
        variable_##N(&u.s,0); \
        if (u.w[N]!=(WORD_MASK & ~mask)) return 5; \
        variable_##N(&u.s,3); \
        if (u.w[N]!=WORD_MASK) return 6; \
        volatile_clear_##N(&u.s); \
        if (u.w[N]!=(WORD_MASK & ~mask)) return 7; \
        for (i=0;i<N;++i) if(u.w[i]!=SENTINEL) return 8; \
        if (u.w[N+1]!=SENTINEL) return 9; \
        return 0; \
}
FIELD_CASE(1)
FIELD_CASE(3)
FIELD_CASE(4)
FIELD_CASE(22)
FIELD_CASE(90)
FIELD_CASE(127)

int main(void)
{
        int rc;
        if ((rc=check_1())) return rc;
        if ((rc=check_3())) return 10+rc;
        if ((rc=check_4())) return 20+rc;
        if ((rc=check_22())) return 30+rc;
        if ((rc=check_90())) return 40+rc;
        if ((rc=check_127())) return 50+rc;
        return 0;
}
