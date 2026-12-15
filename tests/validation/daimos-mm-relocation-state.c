/* Original relocation-state cases from the legacy host suite.
 * Current native MM, VM, FS and runqueue implementation is linked.
 */
#include "mm.h"
#include "proc.h"
#include "vm.h"
#include "vm_pdp6.h"
#include "file.h"
#include "vfs.h"

struct mm_extent mm_extents[MM_MAX_EXTENTS];
unsigned int mm_extent_capacity;
int mm_extent_count;
kword_t mm_arenas[MM_MAX_ARENAS];
kword_t mm_core_words;
int mm_arena_count;
static struct proc records[8];
struct proc *proc_table = records;
unsigned int proc_slots = 8U;
unsigned int proc_high_slot = 4U;
kword_t proc_current_slot;
kword_t proc_runq_head;

/* Stable fixture u-areas lie outside the managed relocation arenas. */
static void
test_set_uarea(unsigned int slot)
{
        kword_t base = 0340000UL + (kword_t)slot * PROC_UAREA_WORDS;
        kword_t *words = (kword_t *)(unsigned long)base;
        unsigned int i;
        PROC_SET_META_LH(&proc_table[slot], base);
        proc_table[slot].meta |= (kword_t)PROC_F_UAREA << PROC_FLAGS_SHIFT;
        for (i = 0U; i < PROC_UAREA_WORDS; ++i)
                words[i] = 0UL;
}

#define check(ok, what) do { if (!(ok)) return __LINE__; } while (0)

int
main(void)
{
        kword_t base, blocker, multi_p1, multi_p2, multi_p3;
        kword_t uarea_base, pipe_desc, hold_a;
        kword_t *src, *dst;
        unsigned int i;

        mm_boot_init(0400000UL);
        check(mm_add_free(0200000UL, 010000UL) == MM_OK,
            "add compaction low range");
        check(mm_add_free(0300000UL, 04000UL) == MM_OK,
            "add compaction high range");
        check(mm_alloc(02000UL, MM_TYPE_MODULE, 7U, MM_ALLOC_LOW,
            &base) == MM_OK && base == 0200000UL,
            "place compaction blocker");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 1U,
            MM_ALLOC_LOW, &base) == MM_OK && base == 0202000UL,
            "place movable process");
        proc_table[1].meta = 1UL;
        PROC_SET_META_LH(&proc_table[1], 0340000UL);
        proc_table[1].meta |=
            (kword_t)PROC_F_UAREA << PROC_FLAGS_SHIFT;
        PROC_CTL_WORD(&proc_table[1]) = 0UL;
        proc_table[1].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&proc_table[1], PROC_SRUN);
        proc_runq_head = 0UL;
        proc_runq_add(1U);
        VM_PDP6_SET_SPACE(&proc_table[1], 02000UL, base);
        src = (kword_t *)(unsigned long)base;
        for (i = 0U; i < 02000U; ++i)
                src[i] = 0123456700000UL + (kword_t)i;

        check(mm_alloc(06000UL, MM_TYPE_KERNEL_DYNAMIC, 9U, MM_ALLOC_LOW,
            &base) == MM_OK, "compact fragmented process range");
        check(base == 0202000UL, "compacted allocation base");
        check(VM_PDP6_BASE(&proc_table[1]) == 0302000UL,
            "process was not moved upward");
        dst = (kword_t *)(unsigned long)VM_PDP6_BASE(&proc_table[1]);
        for (i = 0U; i < 02000U; ++i)
                check(dst[i] == 0123456700000UL + (kword_t)i,
                    "process image changed during move");
        check(PROC_STATE(&proc_table[1]) == PROC_SRUN &&
            PROC_STOP_REASONS(&proc_table[1]) == 0U,
            "MM stop leaked after runnable process move");
        check(proc_runq_head == 1UL && PROC_RUNQ_NEXT(&proc_table[1]) == 0U,
            "MM move lost runnable queue member");
        proc_current_slot = 1UL;
        check(vm_extent_move(1U, VM_PDP6_BASE(&proc_table[1]),
            VM_SPACE_WORDS(&proc_table[1]),
            VM_PDP6_BASE(&proc_table[1]) + VM_EXTENT_ALIGN_WORDS) == MM_ERR_BUSY,
            "current process was movable");
        proc_current_slot = 0UL;
        check(mm_pin(VM_PDP6_BASE(&proc_table[1])) == MM_OK,
            "pin moved process");
        check(mm_unpin(VM_PDP6_BASE(&proc_table[1])) == MM_OK,
            "unpin moved process");
        PROC_CTL_WORD(&proc_table[1]) |= PROC_USER_MAP_BIT;
        check(vm_extent_move(1U, VM_PDP6_BASE(&proc_table[1]),
            VM_SPACE_WORDS(&proc_table[1]),
            VM_PDP6_BASE(&proc_table[1]) + VM_EXTENT_ALIGN_WORDS) == MM_ERR_BUSY,
            "live user mapping was movable");
        PROC_CTL_WORD(&proc_table[1]) &= ~PROC_USER_MAP_BIT;

        /* Compaction may need more than one process move.  Exercise three
         * consecutive moves while preserving the executive state that makes
         * those processes interesting: an interruptible pipe sleeper, a WAIT
         * sleeper, and a job-control stopped process.  The file table lives in
         * the stable u-area, so duplicate descriptors for the same pipe must
         * remain byte-for-byte unchanged while the user extent moves. */
        proc_runq_head = 0UL;
        mm_boot_init(0400000UL);
        check(mm_add_free(0200000UL, 016000UL) == MM_OK,
            "add multi-move compaction range");
        check(mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 7U, MM_ALLOC_LOW,
            &blocker) == MM_OK && blocker == 0200000UL,
            "allocate multi-move low blocker");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 1U,
            MM_ALLOC_LOW, &multi_p1) == MM_OK && multi_p1 == 0202000UL,
            "allocate pipe sleeper extent");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 2U,
            MM_ALLOC_LOW, &multi_p2) == MM_OK && multi_p2 == 0204000UL,
            "allocate WAIT sleeper extent");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 3U,
            MM_ALLOC_LOW, &multi_p3) == MM_OK && multi_p3 == 0206000UL,
            "allocate stopped extent");
        check(mm_free(blocker, MM_TYPE_KERNEL_DYNAMIC, 7U) == MM_OK,
            "free multi-move low blocker");

        proc_table[1].meta = 1UL;
        test_set_uarea(1U);
        uarea_base = PROC_UAREA_BASE(&proc_table[1]);
        proc_table[1].sched = PROC_SCHED_DEFAULT |
            ((kword_t)PROC_WAIT_INTR << PROC_WAIT_SHIFT) | 012345UL;
        PROC_SET_STATE(&proc_table[1], PROC_SLEEP);
        VM_PDP6_SET_SPACE(&proc_table[1], 02000UL, multi_p1);
        pipe_desc = VFS_NODE(7U, 1U, 01234U) | FILE_META_READ;
        PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 6UL) =
            pipe_desc;
        PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 7UL) = 0777UL;
        PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 14UL) =
            pipe_desc;
        PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 15UL) = 0777UL;

        proc_table[2].meta = 2UL;
        test_set_uarea(2U);
        proc_table[2].sched = PROC_SCHED_DEFAULT |
            ((kword_t)PROC_WAIT_CHILD << PROC_WAIT_SHIFT);
        PROC_SET_STATE(&proc_table[2], PROC_SLEEP);
        VM_PDP6_SET_SPACE(&proc_table[2], 02000UL, multi_p2);

        proc_table[3].meta = 3UL;
        test_set_uarea(3U);
        PROC_CTL_WORD(&proc_table[3]) =
            (kword_t)PROC_STOP_JOB << PROC_STOP_SHIFT;
        proc_table[3].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&proc_table[3], PROC_STOP);
        VM_PDP6_SET_SPACE(&proc_table[3], 02000UL, multi_p3);
        proc_high_slot = 4U;

        check(mm_alloc(010000UL, MM_TYPE_KERNEL_DYNAMIC, 9U, MM_ALLOC_LOW,
            &base) == MM_OK, "compact through three process extents");
        check(base == 0200000UL, "multi-move compacted allocation base");
        check(VM_PDP6_BASE(&proc_table[1]) == 0214000UL &&
            VM_PDP6_BASE(&proc_table[2]) == 0212000UL &&
            VM_PDP6_BASE(&proc_table[3]) == 0210000UL,
            "multi-move process placement incorrect");
        check(PROC_STATE(&proc_table[1]) == PROC_SLEEP &&
            PROC_WAIT_CLASS(&proc_table[1]) == PROC_WAIT_INTR &&
            PROC_WAIT_CHANNEL(&proc_table[1]) == 012345UL,
            "pipe sleeper state changed during compaction");
        check(PROC_STATE(&proc_table[2]) == PROC_SLEEP &&
            PROC_WAIT_CLASS(&proc_table[2]) == PROC_WAIT_CHILD &&
            PROC_WAIT_CHANNEL(&proc_table[2]) == 0UL,
            "WAIT sleeper state changed during compaction");
        check(PROC_STATE(&proc_table[3]) == PROC_STOP &&
            PROC_STOP_REASONS(&proc_table[3]) == PROC_STOP_JOB,
            "job-control stop changed during compaction");
        check(PROC_UAREA_BASE(&proc_table[1]) == uarea_base &&
            PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 6UL) ==
            pipe_desc &&
            PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 7UL) ==
            0777UL &&
            PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 14UL) ==
            pipe_desc &&
            PROC_UAREA_WORD(&proc_table[1], PROC_FILE_TABLE_OFFSET + 15UL) ==
            0777UL, "duplicate pipe descriptors changed during compaction");
        check(!PROC_TRANSITION(&proc_table[1]) &&
            !PROC_TRANSITION(&proc_table[2]) &&
            !PROC_TRANSITION(&proc_table[3]),
            "compaction left process transition state set");
        check(mm_free(base, MM_TYPE_KERNEL_DYNAMIC, 9U) == MM_OK,
            "free multi-move compacted allocation");
        for (i = 1U; i <= 3U; ++i) {
                check(mm_free(VM_PDP6_BASE(&proc_table[i]),
                    MM_TYPE_PROCESS, i) == MM_OK,
                    "free multi-move process extent");
                proc_table[i].meta = 0UL;
                proc_table[i].sched = 0UL;
                VM_SPACE_RESET(&proc_table[i]);
        }
        proc_high_slot = 4U;

        /* A live user mapping is an immovable and unswappable island.  If the
         * free total is sufficient but the island prevents an aligned fit, MM
         * must preserve the current hard VM ownership refusal (-5), not
         * collapse it into physical pressure. See MEMORY-MANAGEMENT.MD. */
        mm_boot_init(0400000UL);
        check(mm_add_free(0200000UL, 06000UL) == MM_OK,
            "add mapping-held fragmentation range");
        check(mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 7U, MM_ALLOC_LOW,
            &hold_a) == MM_OK && hold_a == 0200000UL,
            "allocate mapping-held low holder");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 1U,
            MM_ALLOC_LOW, &multi_p1) == MM_OK && multi_p1 == 0202000UL,
            "allocate mapping-held process");
        check(mm_free(hold_a, MM_TYPE_KERNEL_DYNAMIC, 7U) == MM_OK,
            "free mapping-held low holder");
        proc_table[1].meta = 1UL;
        test_set_uarea(1U);
        PROC_CTL_WORD(&proc_table[1]) |= PROC_USER_MAP_BIT;
        proc_table[1].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&proc_table[1], PROC_SLEEP);
        VM_PDP6_SET_SPACE(&proc_table[1], 02000UL, multi_p1);
        proc_high_slot = 2U;
        check(mm_alloc_aligned(04000UL, 02000UL, MM_TYPE_KERNEL_DYNAMIC, 9U,
            MM_ALLOC_LOW, &base) == MM_ERR_BUSY,
            "mapping-held island did not preserve typed hard refusal");
        check(VM_PDP6_BASE(&proc_table[1]) == multi_p1 &&
            PROC_USER_MAPPING_HELD(&proc_table[1]),
            "mapping-held island moved during failed compaction");
        PROC_CTL_WORD(&proc_table[1]) &= ~PROC_USER_MAP_BIT;
        check(mm_free(multi_p1, MM_TYPE_PROCESS, 1U) == MM_OK,
            "free mapping-held process");
        proc_table[1].meta = 0UL;
        proc_table[1].sched = 0UL;
        VM_SPACE_RESET(&proc_table[1]);

        /* Physical pins have the same fragmentation semantics as user-mapping
         * holds, but exercise the MM pin count rather than process control. */
        mm_boot_init(0400000UL);
        check(mm_add_free(0200000UL, 06000UL) == MM_OK,
            "add pinned fragmentation range");
        check(mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 7U, MM_ALLOC_LOW,
            &hold_a) == MM_OK && hold_a == 0200000UL,
            "allocate pinned low holder");
        check(mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 1U,
            MM_ALLOC_LOW, &multi_p1) == MM_OK && multi_p1 == 0202000UL,
            "allocate pinned process");
        check(mm_free(hold_a, MM_TYPE_KERNEL_DYNAMIC, 7U) == MM_OK,
            "free pinned low holder");
        proc_table[1].meta = 1UL;
        test_set_uarea(1U);
        proc_table[1].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&proc_table[1], PROC_SLEEP);
        VM_PDP6_SET_SPACE(&proc_table[1], 02000UL, multi_p1);
        check(mm_pin(multi_p1) == MM_OK, "pin fragmentation island");
        proc_high_slot = 2U;
        check(mm_alloc_aligned(04000UL, 02000UL, MM_TYPE_KERNEL_DYNAMIC, 9U,
            MM_ALLOC_LOW, &base) == MM_ERR_FRAGMENTED,
            "pinned island was not reported as fragmentation");
        check(VM_PDP6_BASE(&proc_table[1]) == multi_p1 &&
            mm_is_pinned(multi_p1),
            "pinned island moved during failed compaction");
        check(mm_unpin(multi_p1) == MM_OK, "unpin fragmentation island");
        check(mm_free(multi_p1, MM_TYPE_PROCESS, 1U) == MM_OK,
            "free pinned process");
        proc_table[1].meta = 0UL;
        proc_table[1].sched = 0UL;
        VM_SPACE_RESET(&proc_table[1]);
        proc_high_slot = 4U;

        return 0;
}
