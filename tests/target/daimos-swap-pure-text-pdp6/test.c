#include "proc_swap.h"
#include "vm_pdp6.h"
#include "exec.h"
#include "bstore.h"
#include "bcache.h"
#include "fs_mres.h"
#include "memfs.h"
#include "proc_storage_map.h"
#include "mm.h"
#include "vm.h"
#include "syscall.h"

#define TEST_WORDS       04000U
#define TEST_TEXT_WORDS  01000U
#define TEST_BLOCKS      (TEST_WORDS / DSK_WORDS_PER_SECTOR)
#ifndef TEST_MOUNT_ID
#define TEST_MOUNT_ID 1U
#endif
#define TEST_MOUNT_CAPACITY 26U
#define TEST_IMAGE_WORDS 02000U
#define TEST_BLOCK_PAYLOAD (TEST_IMAGE_WORDS + TEST_IMAGE_WORDS / 0200U)
#define TEST_SOURCE 040000UL
#define TEST_RESTORE 050000UL
#define TEST_NODE VFS_NODE(MEMFS_PROVIDER, \
    VFS_MOUNT_KIND(TEST_MOUNT_ID, MEMFS_KIND_NODE), 012345U)

static struct proc processes[4];
static struct proc_swap_record records[4];
/* The one-word backing record recovers its provider from the live mount. */
vnode_t vfs_mount_root[TEST_MOUNT_CAPACITY];
vnode_t *vfs_mount_root_base = vfs_mount_root;
kword_t *dtfs_media_base;
kword_t vfs_mount_limit = TEST_MOUNT_CAPACITY;
static kword_t storage_modes[1];
static kword_t uarea[PROC_UAREA_WORDS];
static kword_t victim_uareas[3][PROC_UAREA_WORDS];
/* Physical fixture arenas, separated from the deposited executable. */
#define resident ((kword_t *)(unsigned long)TEST_SOURCE)
#define restored ((kword_t *)(unsigned long)TEST_RESTORE)
struct mm_extent mm_extents[MM_MAX_EXTENTS];
unsigned int mm_extent_capacity = MM_MAX_EXTENTS;
int mm_extent_count;
int mm_arena_count = 1;
kword_t mm_arenas[MM_MAX_ARENAS] = { (014000UL << 18U) | TEST_SOURCE };
kword_t mm_core_words = 060000UL;
static kword_t swap_image[TEST_WORDS];
static kword_t exec_text[02000];
static kword_t backing_bits[1];
static int exec_compressed;
static int boot_probe;
static int refuse_read;
static int refuse_write;
static kword_t words_written;
static kword_t words_read;

struct proc *proc_table = processes;
unsigned int proc_slots = 2U;
unsigned int proc_high_slot = 2U;
kword_t proc_sched_cursor;
/* The production kernel owns this word in kcore_pi_pdp6.s.  This
 * standalone target fixture executes in slot zero and swaps slot one;
 * supply the same shared data symbol without linking the full PI core.
 */
kword_t proc_current_slot = 0UL;
kword_t proc_runq_head;
kword_t proc_rt_owner;
kword_t proc_timer_clock;
kword_t proc_timer_next;
kword_t proc_sched_age_phase;
kword_t proc_sched_deferred_ticks;
kword_t proc_finish_last_tick;
kword_t proc_swap_pressure_ticks;
kword_t file_table;
kword_t backing_region_count;
kword_t fs_block_workspace[DSK_WORDS_PER_SECTOR];
/* The harness expects zero for a completed successful test.  Initialize
 * this word to a nonzero sentinel in the load image: an interrupted or
 * timed-out run must not pass simply because BSS began at zero.  _start
 * overwrites it only after the target test function actually returns.
 * This safeguard was first identified in historical v156 test work.
 */
kword_t daimos_swap_pure_text_pdp6_result = 0777777777777UL;

static void
copy_words(kword_t *dst, const kword_t *src, unsigned int words)
{
        unsigned int i;

        for (i = 0U; i < words; ++i)
                dst[i] = src[i];
}

void
bcache_workspace_invalidate(void)
{
}

void
fs_zero_words(kword_t *dst, unsigned int words)
{
        unsigned int i;

        for (i = 0U; i < words; ++i)
                dst[i] = 0UL;
}

int
backstore_write(kword_t first, kword_t blocks, const kword_t *buf)
{
        kword_t offset;

        if (refuse_write || backstore_verify_allocated(first, blocks) != 0)
                return -1;
        offset = first * DSK_WORDS_PER_SECTOR;
        copy_words(swap_image + offset, buf,
            (unsigned int)(blocks * DSK_WORDS_PER_SECTOR));
        words_written += blocks * DSK_WORDS_PER_SECTOR;
        return 0;
}

int
backstore_read(kword_t first, kword_t blocks, kword_t *buf)
{
        kword_t offset;

        /* KINIT probes the last sector before bitmap ownership exists.
         * All other reads must belong to a real allocated run. */
        if (refuse_read || (!(boot_probe && blocks == 1UL &&
            first == backstore_blocks - 1UL) &&
            backstore_verify_allocated(first, blocks) != 0))
                return -1;
        offset = first * DSK_WORDS_PER_SECTOR;
        copy_words(buf, swap_image + offset,
            (unsigned int)(blocks * DSK_WORDS_PER_SECTOR));
        words_read += blocks * DSK_WORDS_PER_SECTOR;
        return 0;
}

int
vfs_stat(vnode_t node, struct vfs_stat *st)
{
        kword_t reloc;
        kword_t payload;

        if (node != TEST_NODE || st == 0)
                return -1;
        reloc = (TEST_IMAGE_WORDS + 35UL) / 36UL;
        payload = exec_compressed ? TEST_BLOCK_PAYLOAD : TEST_IMAGE_WORDS;
        st->type = VFS_TYPE_REG;
        st->size_words = EXEC_DXR_HDR_WORDS + payload + reloc;
        return 0;
}

/* The immutable executable provider exposes the current three-word DXR
 * format. Compressed payload is a legal block stream of 128-word literal
 * runs; the production adapter performs the actual decompression. */
int
vfs_read_words(vnode_t node, unsigned int off, kword_t *buf,
    unsigned int words)
{
        kword_t header[EXEC_DXR_HDR_WORDS];
        unsigned int i, pos, payload, total, group, within;

        if (node != TEST_NODE || buf == 0)
                return -1;
        header[0] = 0447062UL << 18U;
        header[1] = ((kword_t)TEST_IMAGE_WORDS << 18U) | EXEC_DXR_F_PURE |
            (exec_compressed ? EXEC_DXR_F_COMPRESSED : 0UL);
        header[2] = ((kword_t)TEST_TEXT_WORDS << 18U) | 0100UL;
        payload = exec_compressed ? TEST_BLOCK_PAYLOAD : TEST_IMAGE_WORDS;
        total = EXEC_DXR_HDR_WORDS + payload + (TEST_IMAGE_WORDS + 35U) / 36U;
        if (off >= total)
                return 0;
        if (words > total - off)
                words = total - off;
        for (i = 0U; i < words; ++i) {
                pos = off + i;
                if (pos < EXEC_DXR_HDR_WORDS) {
                        buf[i] = header[pos];
                        continue;
                }
                pos -= EXEC_DXR_HDR_WORDS;
                if (pos >= payload) {
                        buf[i] = 0UL;  /* relocation bitmap */
                } else if (!exec_compressed) {
                        buf[i] = exec_text[pos];
                } else {
                        group = pos / 0201U;
                        within = pos % 0201U;
                        buf[i] = within ? exec_text[group * 0200U + within - 1U] :
                            ((kword_t)0177UL << 27U);
                }
        }
        return (int)words;
}

static void
setup_process(int compressed)
{
        unsigned int i;

        vfs_mount_root[TEST_MOUNT_ID - 1U] =
            VFS_NODE(MEMFS_PROVIDER, VFS_MOUNT_KIND(TEST_MOUNT_ID, 1U), 0U);
        proc_slots = proc_high_slot = 2U;
        proc_current_slot = proc_runq_head = proc_sched_cursor = 0UL;
        proc_swap_pressure_ticks = proc_rt_owner = 0UL;
        mm_arenas[0] = (014000UL << 18U) | TEST_SOURCE;
        mm_extent_count = 1;
        mm_extents[0].span = ((kword_t)TEST_WORDS << 18U) | TEST_SOURCE;
        mm_extents[0].meta = ((kword_t)MM_TYPE_PROCESS << MM_TYPE_SHIFT) | 1UL;
        storage_modes[0] = 0UL;         /* both slots begin RESIDENT */
        proc_storage_runtime.words = storage_modes;
        proc_storage_runtime.slots = 2U;

        for (i = 0U; i < PROC_UAREA_WORDS; ++i)
                uarea[i] = 0UL;
        for (i = 0U; i < TEST_WORDS; ++i) {
                resident[i] = 0500000000000UL + (kword_t)i;
                restored[i] = 0UL;
                swap_image[i] = 0UL;
        }
        for (i = 0U; i < 02000U; ++i)
                exec_text[i] = 0400000000000UL + (kword_t)i;
        for (i = 0U; i < TEST_TEXT_WORDS; ++i)
                resident[EXEC_USER_ORIGIN + i] = exec_text[i];
        processes[1].meta =
            ((kword_t)(unsigned long)uarea << PROC_HALF_SHIFT) |
            ((kword_t)PROC_F_UAREA << PROC_FLAGS_SHIFT);
        VM_PDP6_SET_SPACE(&processes[1], TEST_WORDS,
            (kword_t)(unsigned long)resident);
        processes[1].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&processes[1], PROC_STOP);
        records[1].state = 0UL;
        proc_swap_records = records;
        proc_swap_blocks_used = 0UL;
        backing_bits[0] = 0UL;
        backstore_init(backing_bits, TEST_BLOCKS);
        backstore_enabled = 1U;
        exec_compressed = compressed;
        boot_probe = refuse_read = refuse_write = 0;
        words_written = words_read = 0UL;
}

#ifndef TEST_VERIFY_PURE
extern int proc_storage_mode(unsigned int slot);
static int
prepare_owner(unsigned int slot, kword_t base, kword_t words, unsigned int state)
{
        unsigned int i;
        struct proc *q = &processes[slot];

        for (i = 0U; i < PROC_UAREA_WORDS; ++i)
                victim_uareas[slot - 1U][i] = 0UL;
        q->meta = ((kword_t)(unsigned long)victim_uareas[slot - 1U]
            << PROC_HALF_SHIFT) | ((kword_t)PROC_F_UAREA << PROC_FLAGS_SHIFT);
        q->sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(q, state);
        VM_PDP6_SET_SPACE(q, words, base);
        return proc_swap_attach(slot, TEST_NODE, 0UL, 0U);
}


/* The retired vm_space_can_swap helper is no longer an implementation
 * entry point. Exercise the exact physical pin guard and real MRES victim
 * selector, with source-linked attach and allocator operations. */
static int
check_victims(void)
{
        unsigned int i;
        kword_t base;

        setup_process(0);
        mm_extent_count = 0;
        proc_slots = proc_high_slot = 4U;
        proc_storage_runtime.slots = 4U;
        for (i = 1U; i < 4U; ++i) {
                if (mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS,
                    i, MM_ALLOC_LOW, &base) != MM_OK)
                        return 0101;
                if (prepare_owner(i, base, 02000UL, PROC_SRUN))
                        return 0102;
        }
        /* Original legacy ranking: long sleeper, positive nice, then
         * exclusions for live mapping, current owner and physical pin. */
        processes[2].sched &= ~((kword_t)PROC_NICE_MASK << PROC_NICE_SHIFT);
        processes[2].sched |= (kword_t)(PROC_NICE_BIAS + 12U) << PROC_NICE_SHIFT;
        PROC_SET_STATE(&processes[1], PROC_SLEEP);
        processes[1].sched |= ((kword_t)PROC_SLEEP_MASK << PROC_SLEEP_SHIFT) |
            ((kword_t)PROC_WAIT_EVENT << PROC_WAIT_SHIFT);
        if (proc_swap_victim(0U) != 1)
                return 0103;
        PROC_CTL_WORD(&processes[1]) |= PROC_USER_MAP_BIT;
        if (proc_swap_victim(0U) == 1)
                return 0104;
        PROC_CTL_WORD(&processes[1]) &= ~PROC_USER_MAP_BIT;
        processes[1].sched = PROC_SCHED_DEFAULT;
        PROC_SET_STATE(&processes[1], PROC_SRUN);
        if (proc_swap_victim(0U) != 2)
                return 0105;
        proc_current_slot = 2UL;
        if (proc_swap_victim(0U) == 2)
                return 0106;
        proc_current_slot = 0UL;
        base = VM_PDP6_BASE(&processes[2]);
        if (mm_pin(base) != MM_OK)
                return 0107;
        if (proc_swap_victim(0U) == 2 || proc_swap_out(2) == 0 ||
            !mm_is_pinned(base) || VM_PDP6_BASE(&processes[2]) != base ||
            PROC_TRANSITION(&processes[2]) || backstore_blocks_used != 0UL ||
            words_written != 0UL)
                return 0110;
        if (mm_unpin(base) != MM_OK)
                return 0111;
        for (i = 1U; i < 4U; ++i) {
                if (vm_space_destroy(&processes[i], i) != 0)
                        return 0112;
        }
        proc_slots = proc_high_slot = 2U;
        return 0;
}

/* Failure paths must leave the exact published owner, mode and payload
 * intact. Use the existing in-memory backing callbacks, not a second VM. */
static int
check_failures(void)
{
        unsigned int i;
        kword_t backing;
        kword_t mode;

        setup_process(0);
        PROC_SET_STATE(&processes[1], PROC_SLEEP);
        processes[1].sched &= ~((kword_t)PROC_NICE_MASK << PROC_NICE_SHIFT);
        processes[1].sched |= (kword_t)(PROC_NICE_BIAS + 7U) << PROC_NICE_SHIFT;
        if (proc_swap_attach(1, TEST_NODE, 0UL, 0U) != 0)
                return 0120;
        backing = records[1].state;
        mode = storage_modes[0];
        /* The advertised disk pool is one sector smaller than the image. */
        backstore_blocks = TEST_BLOCKS - 1U;
        if (proc_swap_out(1) == 0 || backstore_blocks_used ||
            records[1].state != backing || storage_modes[0] != mode ||
            VM_PDP6_BASE(&processes[1]) != TEST_SOURCE ||
            mm_extent_count != 1 || mm_is_pinned(TEST_SOURCE) ||
            PROC_TRANSITION(&processes[1]))
                return 0121;
        backstore_blocks = TEST_BLOCKS;
        refuse_write = 1;
        if (proc_swap_out(1) == 0 || backstore_blocks_used ||
            records[1].state != backing || storage_modes[0] != mode ||
            VM_PDP6_BASE(&processes[1]) != TEST_SOURCE ||
            mm_extent_count != 1 || mm_is_pinned(TEST_SOURCE) ||
            PROC_TRANSITION(&processes[1]))
                return 0122;
        refuse_write = 0;
        for (i = 0U; i < TEST_WORDS; ++i) {
                kword_t expected = 0500000000000UL + (kword_t)i;
                if (i >= EXEC_USER_ORIGIN && i < EXEC_USER_ORIGIN + TEST_TEXT_WORDS)
                        expected = exec_text[i - EXEC_USER_ORIGIN];
                if (resident[i] != expected)
                        return 0123;
        }
        if (proc_swap_out(1) != 0 || backstore_blocks_used != TEST_BLOCKS ||
            words_written != TEST_WORDS || mm_extent_count != 0 ||
            VM_PDP6_BASE(&processes[1]) != 0UL)
                return 0124;
        backing = records[1].state;
        mode = storage_modes[0];
        refuse_read = 1;
        if (proc_swap_in(1) == 0 || backstore_blocks_used != TEST_BLOCKS ||
            proc_swap_blocks_used != TEST_BLOCKS || records[1].state != backing ||
            storage_modes[0] != mode || VM_PDP6_BASE(&processes[1]) != 0UL ||
            mm_extent_count != 0 || PROC_TRANSITION(&processes[1]))
                return 0125;
        refuse_read = 0;
        if (proc_swap_in(1) != 0 || backstore_blocks_used || proc_swap_blocks_used ||
            words_read != TEST_WORDS || mm_extent_count != 1 ||
            VM_PDP6_BASE(&processes[1]) != TEST_RESTORE ||
            PROC_STATE(&processes[1]) != PROC_SLEEP ||
            PROC_NICE_ENCODED(&processes[1]) != PROC_NICE_BIAS + 7U ||
            storage_modes[0] != 0UL || mm_is_pinned(TEST_RESTORE))
                return 0126;
        for (i = 0U; i < TEST_WORDS; ++i) {
                kword_t expected = 0500000000000UL + (kword_t)i;
                if (i >= EXEC_USER_ORIGIN && i < EXEC_USER_ORIGIN + TEST_TEXT_WORDS)
                        expected = exec_text[i - EXEC_USER_ORIGIN];
                if (restored[i] != expected)
                        return 0127;
        }
        if (proc_swap_detach(1) != 0 ||
            mm_free(TEST_RESTORE, MM_TYPE_PROCESS, 1U) != MM_OK)
                return 0130;
        return 0;
}
/* Legacy multi-victim geometry: two free islands separated by a fixed
 * blocker. After one eviction total free words suffice, but no aligned
 * 06000-word run exists. Both sleepers must leave before allocation. */

static void
setup_empty_pair(void)
{
        setup_process(0);
        mm_extent_count = 0;
        proc_slots = proc_high_slot = 3U;
        proc_storage_runtime.slots = 3U;
        records[2].state = 0UL;
        processes[2].meta = processes[2].sched = 0UL;
        VM_SPACE_RESET(&processes[2]);
}

static int
check_multi_reclaim(void)
{
        kword_t low, blocker, middle, a, b, base;
        unsigned int i;
        kword_t *data;

        setup_empty_pair();
        mm_arenas[0] = (012000UL << 18U) | TEST_SOURCE;
        if (mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 6U, MM_ALLOC_LOW, &low) ||
            mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 7U, MM_ALLOC_LOW, &blocker) ||
            mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 8U, MM_ALLOC_LOW, &middle) ||
            mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 1U, MM_ALLOC_LOW, &a) ||
            mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS, 2U, MM_ALLOC_LOW, &b))
                return 0140;
        if (low != TEST_SOURCE || blocker != TEST_SOURCE + 02000UL ||
            middle != TEST_SOURCE + 04000UL || a != TEST_SOURCE + 06000UL ||
            b != TEST_SOURCE + 010000UL)
                return 0141;
        if (mm_free(low, MM_TYPE_KERNEL_DYNAMIC, 6U) ||
            mm_free(middle, MM_TYPE_KERNEL_DYNAMIC, 8U))
                return 0142;
        if (prepare_owner(1U, a, 02000UL, PROC_SLEEP) || prepare_owner(2U, b, 02000UL, PROC_SLEEP))
                return 0143;
        processes[1].sched |= (kword_t)PROC_WAIT_INTR << PROC_WAIT_SHIFT;
        processes[2].sched |= (kword_t)PROC_WAIT_INTR << PROC_WAIT_SHIFT;
        data = (kword_t *)(unsigned long)a;
        for (i = 0U; i < 02000U; ++i)
                data[i] = 0110000000000UL + i;
        data = (kword_t *)(unsigned long)b;
        for (i = 0U; i < 02000U; ++i)
                data[i] = 0220000000000UL + i;
        if (mm_alloc_aligned(06000UL, 02000UL, MM_TYPE_KERNEL_DYNAMIC, 9U,
            MM_ALLOC_LOW, &base) != MM_OK)
                return 0144;
        if (base != TEST_SOURCE + 04000UL || VM_SPACE_ACTIVE(&processes[1]) ||
            VM_SPACE_ACTIVE(&processes[2]) || backstore_blocks_used != TEST_BLOCKS ||
            proc_swap_blocks_used != TEST_BLOCKS || words_written != TEST_WORDS ||
            mm_extent_count != 2)
                return 0145;
        for (i = 0U; i < 02000U; ++i)
                if (swap_image[i] != 0110000000000UL + i ||
                    swap_image[02000U + i] != 0220000000000UL + i)
                        return 0146;
        if (mm_free(base, MM_TYPE_KERNEL_DYNAMIC, 9U) ||
            mm_free(blocker, MM_TYPE_KERNEL_DYNAMIC, 7U))
                return 0147;
        if (vm_space_destroy(&processes[1], 1U) ||
            backstore_blocks_used != TEST_BLOCKS / 2U ||
            proc_swap_blocks_used != TEST_BLOCKS / 2U || records[1].state ||
            !records[2].state || proc_storage_mode(2U) != 1)
                return 0150;
        if (vm_space_destroy(&processes[2], 2U) || backstore_blocks_used ||
            proc_swap_blocks_used || records[2].state || backing_bits[0])
                return 0151;
        return 0;
}

static int
check_destroy_after_refusal(void)
{
        kword_t state;

        setup_process(0);
        PROC_SET_STATE(&processes[1], PROC_SLEEP);
        if (proc_swap_attach(1, TEST_NODE, 0UL, 0U))
                return 0152;
        backstore_blocks = TEST_BLOCKS - 1U;
        if (proc_swap_out(1) == 0 || !VM_SPACE_ACTIVE(&processes[1]) ||
            backstore_blocks_used || proc_swap_blocks_used || backing_bits[0])
                return 0153;
        if (vm_space_destroy(&processes[1], 1U) || VM_SPACE_ACTIVE(&processes[1]) ||
            records[1].state || proc_storage_mode(1U) || mm_extent_count ||
            backstore_blocks_used || backing_bits[0])
                return 0154;

        setup_process(0);
        PROC_SET_STATE(&processes[1], PROC_SLEEP);
        if (proc_swap_attach(1, TEST_NODE, 0UL, 0U) || proc_swap_out(1))
                return 0160;
        state = records[1].state;
        refuse_read = 1;
        if (proc_swap_in(1) == 0 || VM_SPACE_ACTIVE(&processes[1]) ||
            records[1].state != state || mm_extent_count != 0 ||
            backstore_blocks_used != TEST_BLOCKS || proc_swap_blocks_used != TEST_BLOCKS)
                return 0161;
        refuse_read = 0;
        if (vm_space_destroy(&processes[1], 1U) || VM_SPACE_ACTIVE(&processes[1]) ||
            records[1].state || backstore_blocks_used || proc_swap_blocks_used ||
            backing_bits[0] || PROC_SWAP_BACKING_WORD(&processes[1]) ||
            proc_storage_mode(1U) != 0)
                return 0162;
        if (vm_space_destroy(&processes[1], 1U) || backstore_blocks_used ||
            proc_swap_blocks_used || mm_extent_count != 0)
                return 0163;
        return 0;
}

/* Keep both equally ranked disk owners queued. The scheduler chooses
 * slot two after cursor one; slot zero must restore precisely that owner
 * and the one-shot resident dispatch must consume the ready hint. */
static int
check_swapped_fairness(void)
{
        unsigned int i, slot;
        kword_t base;
        kword_t *data;

        setup_empty_pair();
        for (slot = 1U; slot <= 2U; ++slot) {
                if (mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS,
                    slot, MM_ALLOC_HIGH, &base) ||
                    prepare_owner(slot, base, 02000UL, PROC_SRUN))
                        return 0170;
                data = (kword_t *)(unsigned long)base;
                for (i = 0U; i < 02000U; ++i)
                        data[i] = ((kword_t)slot << 30U) | i;
                proc_runq_add(slot);
                if (proc_swap_out(slot) != 0)
                        return 0171;
        }
        proc_sched_cursor = 1UL;
        if (proc_sched_resched_select() != 0U ||
            proc_sched_cursor != (2UL | PROC_SCHED_SWAP_REQUEST))
                return 0172;
        if (proc_swap_service_one() != 01002 ||
            proc_sched_cursor != 01002UL || !VM_SPACE_ACTIVE(&processes[2]) ||
            VM_SPACE_ACTIVE(&processes[1]) || backstore_blocks_used != TEST_BLOCKS / 2U)
                return 0173;
        data = (kword_t *)(unsigned long)VM_PDP6_BASE(&processes[2]);
        for (i = 0U; i < 02000U; ++i)
                if (data[i] != ((2UL << 30U) | i))
                        return 0174;
        if (proc_sched_resched_select() != 2U || proc_sched_cursor != 2UL)
                return 0175;
        proc_runq_remove(2U);
        proc_runq_remove(1U);
        if (vm_space_destroy(&processes[2], 2U) ||
            vm_space_destroy(&processes[1], 1U) || backstore_blocks_used ||
            proc_swap_blocks_used || backing_bits[0] || proc_runq_head)
                return 0176;
        return 0;
}

/* CONT must affect only the stable descriptor/u-area until slot zero
 * completes the real disk restore. No PI-context physical I/O. */
static int
check_swapped_cont(void)
{
        unsigned int i;
        kword_t base;
        kword_t *data;

        setup_empty_pair();
        if (mm_alloc_aligned(02000UL, 02000UL, MM_TYPE_PROCESS,
            1U, MM_ALLOC_HIGH, &base) || prepare_owner(1U, base, 02000UL, PROC_STOP))
                return 0200;
        proc_high_slot = 2U;
        PROC_CTL_WORD(&processes[1]) = (kword_t)PROC_STOP_JOB << PROC_STOP_SHIFT;
        processes[1].sched |= (6UL << PROC_CPU_SHIFT) | (5UL << PROC_SLEEP_SHIFT);
        data = (kword_t *)(unsigned long)base;
        for (i = 0U; i < 02000U; ++i)
                data[i] = 0330000000000UL + i;
        if (proc_swap_out(1) != 0)
                return 0201;
        if (proc_event_apply(1U, SYS_EVENT_CONT) != 0 ||
            PROC_STATE(&processes[1]) != PROC_SRUN || VM_SPACE_ACTIVE(&processes[1]) ||
            PROC_CPU_PENALTY(&processes[1]) || PROC_SLEEP_AGE(&processes[1]) ||
            PROC_STOP_REASONS(&processes[1]) || words_read ||
            proc_runq_head != 1UL || PROC_RUNQ_NEXT(&processes[1]) != 0U)
                return 0202;
        if (proc_sched_resched_select() != 0U ||
            proc_sched_cursor != (1UL | PROC_SCHED_SWAP_REQUEST) || words_read)
                return 0203;
        if (proc_swap_service_one() != 01001 || !VM_SPACE_ACTIVE(&processes[1]) ||
            PROC_STATE(&processes[1]) != PROC_SRUN || backstore_blocks_used ||
            proc_swap_blocks_used)
                return 0204;
        data = (kword_t *)(unsigned long)VM_PDP6_BASE(&processes[1]);
        for (i = 0U; i < 02000U; ++i)
                if (data[i] != 0330000000000UL + i)
                        return 0205;
        proc_runq_remove(1U);
        if (vm_space_destroy(&processes[1], 1U) || proc_runq_head || backing_bits[0])
                return 0206;
        return 0;
}

/* Original direct-slide case: overlapping relocation suffices. No
 * backing allocation or write may occur just to satisfy this request. */
static int
check_slide_without_swap(void)
{
        kword_t low, high, old, base;
        kword_t *data;
        unsigned int i;

        setup_empty_pair();
        mm_arenas[0] = (010000UL << 18U) | TEST_SOURCE;
        if (mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 7U, MM_ALLOC_LOW, &low) ||
            mm_alloc_aligned(04000UL, 02000UL, MM_TYPE_PROCESS, 1U, MM_ALLOC_LOW, &old) ||
            mm_alloc(02000UL, MM_TYPE_KERNEL_DYNAMIC, 8U, MM_ALLOC_LOW, &high))
                return 0210;
        if (low != TEST_SOURCE || old != TEST_SOURCE + 02000UL ||
            high != TEST_SOURCE + 06000UL || mm_free(low, MM_TYPE_KERNEL_DYNAMIC, 7U) ||
            mm_free(high, MM_TYPE_KERNEL_DYNAMIC, 8U) ||
            prepare_owner(1U, old, 04000UL, PROC_SLEEP))
                return 0211;
        data = (kword_t *)(unsigned long)old;
        for (i = 0U; i < 04000U; ++i)
                data[i] = 0440000000000UL + i;
        if (mm_alloc_aligned(04000UL, 02000UL, MM_TYPE_KERNEL_DYNAMIC, 9U,
            MM_ALLOC_LOW, &base) || base != TEST_SOURCE ||
            VM_PDP6_BASE(&processes[1]) != TEST_SOURCE + 04000UL ||
            words_written || backstore_blocks_used || proc_swap_blocks_used ||
            proc_storage_mode(1U) != 0)
                return 0212;
        data = (kword_t *)(unsigned long)VM_PDP6_BASE(&processes[1]);
        for (i = 0U; i < 04000U; ++i)
                if (data[i] != 0440000000000UL + i)
                        return 0213;
        if (mm_free(base, MM_TYPE_KERNEL_DYNAMIC, 9U) ||
            vm_space_destroy(&processes[1], 1U) || mm_extent_count)
                return 0214;
        return 0;
}

/* KINIT allocates the real runtime-sized table, bitmap and packed modes.
 * Check the original reserve and first-fit cases against its publication. */
static int
check_swap_boot(void)
{
        kword_t base, *wp;
        unsigned int i;

        setup_empty_pair();
        proc_swap_records = 0;
        proc_storage_runtime.words = 0;
        backstore_blocks = TEST_BLOCKS;
        boot_probe = 1;
        if (proc_swap_boot_init(8U) != 0)
                return 0220;
        boot_probe = 0;
        wp = (kword_t *)(unsigned long)TEST_SOURCE;
        if (proc_swap_records != (struct proc_swap_record *)wp ||
            backstore_bitmap != wp + 8U || proc_storage_runtime.words != wp + 9U ||
            proc_storage_runtime.slots != 8U || mm_extent_count != 1 ||
            mm_extents[0].span != (012UL << 18U) + TEST_SOURCE ||
            backstore_enabled || backstore_blocks_used || proc_swap_blocks_used ||
            words_read != DSK_WORDS_PER_SECTOR)
                return 0221;
        for (i = 0U; i < 10U; ++i)
                if (wp[i])
                        return 0222;
        backstore_enabled = 1U;
        if (backstore_alloc(1UL, TEST_BLOCKS, &base) == 0 ||
            backstore_alloc(1UL, 0UL, &base) != 0 || base ||
            backstore_blocks_used != 1UL || backstore_free(base, 1UL) ||
            backstore_blocks_used || *backstore_bitmap)
                return 0223;
        return 0;
}

#endif

int
daimos_swap_pure_text_pdp6_test(void)
{
#ifdef TEST_VERIFY_PURE
        setup_process(0);
        resident[0400U] ^= 1UL;
        if (proc_swap_attach(1, TEST_NODE, TEST_TEXT_WORDS, 1U) != 0)
                return 1;
        daimos_swap_pure_text_pdp6_result = 1UL;
        if (proc_swap_out(1) != 0)
                return 2;
        daimos_swap_pure_text_pdp6_result = 3UL;
        return 3;
#else
        kword_t clean_blocks;
        unsigned int i;
        int rc;

        setup_process(0);
        if (proc_swap_attach(1, TEST_NODE, TEST_TEXT_WORDS, 1U) != 0)
                return 1;
        if (proc_swap_out(1) != 0)
                return 2;
        clean_blocks = (TEST_WORDS - 01000UL) / DSK_WORDS_PER_SECTOR;
        if (VM_PDP6_BASE(&processes[1]) != 0UL)
                return 031;
        if (proc_swap_backing_busy(TEST_NODE) == 0)
                return 035;
        if (proc_swap_mount_busy(TEST_MOUNT_ID) == 0)
                return 041;
        if (backstore_blocks_used != clean_blocks)
                return 032;
        if (proc_swap_blocks_used != clean_blocks)
                return 033;
        if (PROC_SWAP_BACKING_WORD(&processes[1]) == 0UL)
                return 034;
        if (proc_swap_in(1) != 0)
                return 4;
        /* A restored resident PURE process retains its executable backing
         * in the per-process swap record until detach, so another mount
         * owner must still see the node and mount as busy.
         */
        if (proc_swap_backing_busy(TEST_NODE) == 0)
                return 036;
        if (proc_swap_mount_busy(TEST_MOUNT_ID) == 0)
                return 042;
        if (VM_PDP6_BASE(&processes[1]) !=
            (kword_t)(unsigned long)restored)
                return 5;
        if (restored[020U] != exec_text[0] ||
            restored[01017U] != exec_text[0777U] ||
            restored[01020U] != 0500000000000UL + 01020UL ||
            backstore_blocks_used != 0UL || proc_swap_blocks_used != 0UL)
                return 6;
        for (i = EXEC_USER_ORIGIN; i < EXEC_USER_ORIGIN + TEST_TEXT_WORDS; ++i)
                if (restored[i] != exec_text[i - EXEC_USER_ORIGIN])
                        return 044;
        for (i = EXEC_USER_ORIGIN + TEST_TEXT_WORDS; i < TEST_WORDS; ++i)
                if (restored[i] != 0500000000000UL + (kword_t)i)
                        return 045;
        if (words_written != clean_blocks * DSK_WORDS_PER_SECTOR ||
            words_read != words_written || PROC_STATE(&processes[1]) != PROC_STOP)
                return 046;
        /* Releasing the resident PURE attachment must clear the remaining
         * source and mount ownership without freeing disk swap twice.
         */
        if (proc_swap_detach(1) != 0 ||
            proc_swap_backing_busy(TEST_NODE) != 0 ||
            proc_swap_mount_busy(TEST_MOUNT_ID) != 0)
                return 043;

        /* A non-PURE image never acquires executable-backed text semantics
         * and therefore uses the historical whole-image swap transaction. */
        setup_process(0);
        resident[0400U] ^= 1UL;
        if (proc_swap_attach(1, TEST_NODE, TEST_TEXT_WORDS, 0U) != 0)
                return 7;
        if (proc_swap_out(1) != 0 || backstore_blocks_used != TEST_BLOCKS)
                return 8;
        if (proc_swap_backing_busy(TEST_NODE) != 0 ||
            proc_swap_mount_busy(TEST_MOUNT_ID) != 0)
                return 9;
        if (proc_swap_in(1) != 0 ||
            restored[0400U] != resident[0400U])
                return 10;

        for (i = 0U; i < TEST_WORDS; ++i) {
                kword_t expected = 0500000000000UL + (kword_t)i;
                if (i >= EXEC_USER_ORIGIN && i < EXEC_USER_ORIGIN + TEST_TEXT_WORDS)
                        expected = exec_text[i - EXEC_USER_ORIGIN];
                if (i == 0400U)
                        expected ^= 1UL;
                if (restored[i] != expected)
                        return 047;
        }
        if (words_written != TEST_WORDS || words_read != TEST_WORDS)
                return 050;
        setup_process(1);
        if (proc_swap_attach(1, TEST_NODE, TEST_TEXT_WORDS, 1U) != 0)
                return 12;
        if (proc_swap_out(1) != 0 || backstore_blocks_used != clean_blocks)
                return 13;
        if (proc_swap_in(1) != 0)
                return 14;
        if (restored[020U] != exec_text[0] ||
            restored[01017U] != exec_text[0777U] ||
            restored[01020U] != 0500000000000UL + 01020UL)
                return 15;

        for (i = EXEC_USER_ORIGIN; i < EXEC_USER_ORIGIN + TEST_TEXT_WORDS; ++i)
                if (restored[i] != exec_text[i - EXEC_USER_ORIGIN])
                        return 051;
        for (i = EXEC_USER_ORIGIN + TEST_TEXT_WORDS; i < TEST_WORDS; ++i)
                if (restored[i] != 0500000000000UL + (kword_t)i)
                        return 052;
        if (words_written != clean_blocks * DSK_WORDS_PER_SECTOR ||
            words_read != words_written)
                return 053;
        rc = check_failures();
        if (rc != 0)
                return rc;
        rc = check_victims();
        if (rc != 0)
                return rc;
        rc = check_multi_reclaim();
        if (rc != 0)
                return rc;
        rc = check_destroy_after_refusal();
        if (rc != 0)
                return rc;
        rc = check_swapped_fairness();
        if (rc != 0)
                return rc;
        rc = check_swapped_cont();
        if (rc != 0)
                return rc;
        rc = check_slide_without_swap();
        if (rc != 0)
                return rc;
        return check_swap_boot();
#endif
}
