/* Original MM boot/arena assertions from the legacy host suite.
 * Link current boot C and native PDP-6 MM assembly, not an allocator model.
 * Exit with the source line of the first failed original assertion.
 */
#include "mm.h"
#include "mm_internal.h"
#include "proc.h"

struct mm_extent mm_extents[MM_MAX_EXTENTS];
unsigned int mm_extent_capacity;
int mm_extent_count;
kword_t mm_arenas[MM_MAX_ARENAS];
kword_t mm_core_words;
int mm_arena_count;

#define check(ok, what) do { if (!(ok)) return __LINE__; } while (0)

int
main(void)
{
        kword_t base;
        unsigned int i;

        mm_boot_init(0100000UL);
        check(mm_add_free(020000UL, 010000UL) == MM_OK,
            "add low bootstrap range");
        check(mm_add_free(050000UL, 030000UL) == MM_OK,
            "add high bootstrap range");
        check(mm_arena_count == 2,
            "non-adjacent managed arenas were coalesced");
        check(MM_ARENA_BASE(mm_arenas[0]) == 020000UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 010000UL,
            "low bootstrap arena changed");
        check(MM_ARENA_BASE(mm_arenas[1]) == 050000UL &&
            MM_ARENA_WORDS(mm_arenas[1]) == 030000UL,
            "high bootstrap arena changed");
        check(mm_extent_count == 0,
            "free arenas consumed allocation descriptors");
        check(mm_largest_free() == 030000UL,
            "largest implicit free-space span incorrect");
        check(mm_alloc_aligned_noreclaim(035000UL, 1UL,
            MM_TYPE_KERNEL_DYNAMIC, 077U, MM_ALLOC_LOW, &base) ==
            MM_ERR_FRAGMENTED,
            "fused fit/free scan did not report fragmented affordable request");
        check(mm_alloc_aligned_noreclaim(050000UL, 1UL,
            MM_TYPE_KERNEL_DYNAMIC, 077U, MM_ALLOC_LOW, &base) ==
            MM_ERR_NOMEM,
            "fused fit/free scan did not report true no-memory request");

        /* Permanent packed MRES must leave allocator bookkeeping once
         * installed.  Removing the used descriptor must trim the managed
         * arena so the physical range cannot become allocatable again. */
        mm_boot_init(0100000UL);
        check(mm_add_free(020000UL, 010000UL) == MM_OK,
            "add permanent MRES test range");
        check(mm_alloc(01000UL, MM_TYPE_MODULE, 7U, MM_ALLOC_LOW, &base) ==
            MM_OK && base == 020000UL, "allocate first permanent MRES");
        check(mm_pin(base) == MM_OK &&
            mm_boot_reserve(base, MM_TYPE_MODULE, 7U) == MM_ERR_INVAL,
            "reserved pinned MRES descriptor");
        check(mm_unpin(base) == MM_OK &&
            mm_boot_reserve(base, MM_TYPE_MODULE, 7U) == MM_OK,
            "commit first permanent MRES");
        check(mm_extent_count == 0 && mm_arena_count == 1 &&
            MM_ARENA_BASE(mm_arenas[0]) == 021000UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 07000UL,
            "permanent MRES remained in managed arena");
        check(mm_free(base, MM_TYPE_MODULE, 7U) == MM_ERR_INVAL,
            "permanent MRES remained allocator managed");
        check(mm_alloc(01000UL, MM_TYPE_MODULE, 8U, MM_ALLOC_LOW, &base) ==
            MM_OK && base == 021000UL, "allocate second permanent MRES");
        check(mm_boot_reserve(base, MM_TYPE_MODULE, 8U) == MM_OK &&
            mm_extent_count == 0 &&
            MM_ARENA_BASE(mm_arenas[0]) == 022000UL,
            "second permanent MRES did not advance arena base");

        /* Boot free-space bookkeeping has a separate tiny arena table.
         * Adjacent returns must still merge when every arena slot is occupied. */
        mm_boot_init(0100000UL);
        for (i = 0U; i < MM_MAX_ARENAS; ++i)
                check(mm_add_free(01001UL + (kword_t)i * 4UL, 1UL) == MM_OK,
                    "fill arena table for right merge");
        check(mm_arena_count == MM_MAX_ARENAS, "arena table not full");
        check(mm_add_free(01000UL, 1UL) == MM_OK,
            "full-arena right-adjacent add failed");
        check(mm_arena_count == MM_MAX_ARENAS &&
            MM_ARENA_BASE(mm_arenas[0]) == 01000UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 2UL,
            "full-arena right merge incorrect");

        mm_boot_init(0100000UL);
        for (i = 0U; i < MM_MAX_ARENAS; ++i)
                check(mm_add_free(01000UL + (kword_t)i * 4UL, 1UL) == MM_OK,
                    "fill arena table for left merge");
        check(mm_add_free(01001UL, 1UL) == MM_OK,
            "full-arena left-adjacent add failed");
        check(mm_arena_count == MM_MAX_ARENAS &&
            MM_ARENA_BASE(mm_arenas[0]) == 01000UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 2UL,
            "full-arena left merge incorrect");

        mm_boot_init(0100000UL);
        for (i = 0U; i < MM_MAX_ARENAS; ++i)
                check(mm_add_free(01001UL + (kword_t)i * 2UL, 1UL) == MM_OK,
                    "fill arena table for bridge merge");
        check(mm_add_free(01002UL, 1UL) == MM_OK,
            "full-arena bridge add failed");
        check(mm_arena_count == MM_MAX_ARENAS - 1 &&
            MM_ARENA_BASE(mm_arenas[0]) == 01001UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 3UL,
            "full-arena bridge merge incorrect");

        /* Model KINIT's real topology: low permanent space, a high tail above
         * the disposable stack, then a third arena as MRES source packages
         * become dead.  Later reclaim bridges the low/source arenas without
         * ever requiring a fourth arena. */
        mm_boot_init(0100000UL);
        check(mm_add_free(020000UL, 010000UL) == MM_OK,
            "add KINIT low arena");
        check(mm_add_free(077000UL, 01000UL) == MM_OK,
            "add KINIT high arena");
        check(mm_add_free(030000UL, 020000UL) == MM_OK &&
            mm_arena_count == 2, "extend KINIT low arena");
        check(mm_add_free(060000UL, 01000UL) == MM_OK &&
            mm_arena_count == 3, "add KINIT MRES-source arena");
        check(mm_add_free(061000UL, 01000UL) == MM_OK &&
            mm_arena_count == 3, "extend KINIT MRES-source arena");
        check(mm_add_free(050000UL, 010000UL) == MM_OK &&
            mm_arena_count == 2 &&
            MM_ARENA_BASE(mm_arenas[0]) == 020000UL &&
            MM_ARENA_WORDS(mm_arenas[0]) == 042000UL,
            "KINIT reclaim did not bridge managed arenas");

        /* Allocation descriptors now describe allocated memory only. */
        mm_boot_init(0100000UL);
        check(mm_add_free(01000UL, 02000UL) == MM_OK,
            "add descriptor-capacity arena");
        for (i = 0U; i < mm_extent_capacity; ++i)
                check(mm_alloc(1UL, MM_TYPE_KERNEL_DYNAMIC, i + 1U,
                    MM_ALLOC_LOW, &base) == MM_OK,
                    "fill allocated-only descriptor table");
        check(mm_extent_count == (int)mm_extent_capacity,
            "allocated-only descriptor table not full");
        check(mm_alloc(1UL, MM_TYPE_KERNEL_DYNAMIC, 0777U,
            MM_ALLOC_LOW, &base) == MM_ERR_DESCRIPTORS,
            "descriptor exhaustion not reported");

        /* Restore the original bootstrap layout for the following tests. */
        mm_boot_init(0100000UL);
        check(mm_add_free(020000UL, 010000UL) == MM_OK,
            "restore low bootstrap range");
        check(mm_add_free(050000UL, 030000UL) == MM_OK,
            "restore high bootstrap range");

        check(mm_alloc_aligned(03000UL, 02000UL, MM_TYPE_PROCESS, 1U,
            MM_ALLOC_HIGH, &base) == MM_OK, "aligned high allocation");
        check((base & 01777UL) == 0UL, "process base is not 02000 aligned");
        check(base == 074000UL, "unexpected high process placement");
        check(mm_free(base, MM_TYPE_PROCESS, 1U) == MM_OK,
            "free aligned process");
        check(mm_extent_count == 0 && mm_arena_count == 2,
            "free crossed reserved bootstrap hole");

        check(mm_alloc(01000UL, MM_TYPE_MODULE, 7U, MM_ALLOC_LOW,
            &base) == MM_OK, "low module allocation");
        check(base == 020000UL, "module did not use low preference");
        check(mm_pin(base) == MM_OK, "pin module");
        check(mm_free(base, MM_TYPE_MODULE, 7U) == MM_ERR_BUSY,
            "pinned module was freed");
        check(mm_unpin(base) == MM_OK, "unpin module");
        check(mm_free(base, MM_TYPE_MODULE, 7U) == MM_OK,
            "free module");

        return 0;
}
