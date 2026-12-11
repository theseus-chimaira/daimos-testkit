/* Appended to the existing native v1384 fixture. The real candidate
 * transaction and MM range/storage-map ASM are linked separately.
 * The provider and MM allocator are controlled, as in v1384. */
#include "proc_pure_zero_tail_v20261211_5.h"
extern int pdp6_pure_detach_v1609(unsigned int, struct proc *, kword_t);
#define ZERO_END_V5 (TEXT + 020UL)

static int fail_load_v5;
static int load_v5(kword_t backing, kword_t base, kword_t area, kword_t words)
{
        kword_t *dest = (kword_t *)(unsigned long)base;
        unsigned int i;
        if (backing != BACKING || base != RESTORE || area != UAREA ||
            words != WORDS || pi_depth_v1381)
                return -1;
        for (i = 020U; i < ZERO_END_V5; ++i)
                dest[i] = TEXT_PATTERN;
        /* An initialized DATA word must not survive zero-tail restore. */
        dest[ZERO_END_V5] = 012345UL;
        return fail_load_v5 ? -1 : 0;
}

static void reset_zero_v5(void)
{
        struct mm_extent e;
        kword_t *source = (kword_t *)(unsigned long)SOURCE;
        unsigned int i;
        reset_prefix_v1384();
        for (i = 0; i < WORDS; ++i)
                source[i] = i >= 020U && i < ZERO_END_V5 ?
                    TEXT_PATTERN : 0UL;
        /* Retain the unrelated kernel U-area in the physical MM table. */
        e = mm_extents[0];
        mm_extents[0].span = (PROC_UAREA_WORDS << 18U) | UAREA;
        mm_extents[0].meta = ((kword_t)MM_TYPE_KERNEL_DYNAMIC <<
            MM_TYPE_SHIFT) | SLOT;
        mm_extents[1] = e;
        mm_extent_count = 2;
        fail_load_v5 = 0;
}

static int zero_drop_v5(void)
{
        struct proc *p = &process_slots[SLOT];
        if (proc_pure_ram_drop_v1381(SLOT) != MM_OK)
                return 1;
        if (mm_extent_count != 1 || VM_PDP6_BASE(p) ||
            PROC_TRANSITION(p) ||
            !(PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5) ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_PACKED) != 0 ||
            proc_pure_no_user_owner_v20261211_5(SLOT) != 0)
                return 4;
        return 0;
}

int main(void)
{
        struct proc *p = &process_slots[SLOT];
        kword_t *dest = (kword_t *)(unsigned long)RESTORE;
        kword_t *source = (kword_t *)(unsigned long)SOURCE;
        unsigned int i;
        int rc;

        reset_zero_v5();
        rc = zero_drop_v5();
        if (rc) return 0100 + rc;
        /* No private user extent, only existing U-area. */
        PROC_SET_TRANSITION(p);
        refuse_restore_alloc = 1;
        if (proc_pure_ram_restore_v1391(SLOT, load_v5) != MM_ERR_NOMEM ||
            mm_extent_count != 1 || PROC_TRANSITION(p))
                return 0201;
        refuse_restore_alloc = 0;
        fail_load_v5 = 1;
        PROC_SET_TRANSITION(p);
        if (proc_pure_ram_restore_v1391(SLOT, load_v5) != MM_ERR_INVAL ||
            mm_extent_count != 1 || PROC_TRANSITION(p) ||
            !(PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5))
                return 0202;
        fail_load_v5 = 0;
        PROC_SET_TRANSITION(p);
        if (proc_pure_ram_restore_v1391(SLOT, load_v5) != MM_OK ||
            VM_PDP6_BASE(p) != RESTORE || mm_extent_count != 2 ||
            PROC_TRANSITION(p) || (PROC_CRED_WORD(p) &
            PROC_PURE_ZERO_TAIL_V20261211_5))
                return 0203;
        for (i = 0; i < WORDS; ++i)
                if (dest[i] != (i >= 020U && i < ZERO_END_V5 ?
                    TEXT_PATTERN : 0UL))
                        return 0204;
        /* A single nonzero writable word must preserve the RAW extent. */
        reset_zero_v5();
        source[WORDS-1] = 1UL;
        if (proc_pure_ram_drop_v1381(SLOT) != MM_OK)
                return 0301;
        if (PROC_TRANSITION(p) ||
            mm_extent_count != 2 || source[WORDS-1] != 1UL ||
            (PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5))
                return 0302;
        PROC_SET_TRANSITION(p);
        if (proc_pure_ram_restore_v1391(SLOT, load_v5) != MM_OK ||
            dest[WORDS-1] != 1UL || PROC_TRANSITION(p) ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_RESIDENT))
                return 0303;
        /* Terminal cleanup needs no restored APR or source media. */
        reset_zero_v5();
        rc = zero_drop_v5();
        if (rc) return 0400 + rc;
        PROC_SET_STATE(p, PROC_ZOMB);
        PROC_SET_TRANSITION(p);
        if (pdp6_pure_detach_v1609(SLOT, p, BACKING) != MM_OK ||
            mm_extent_count != 1 ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_RESIDENT) != 0)
                return 0501;
        if (pi_depth_v1381 || pi_disable_count_v1381 != pi_restore_count_v1381)
                return 0502;
        return 0;
}
