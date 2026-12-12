/* Appended to existing v1384 native fixture. */
#include "exec.h"
unsigned int proc_high_slot = SLOT + 1U;
kword_t proc_sched_cursor;
kword_t proc_swap_pressure_ticks;
static int fail_load_v10;

extern int proc_pure_mres_reclaim_v1612(kword_t,kword_t,unsigned int);
extern int proc_pure_mres_service_v1612(kword_t);
extern int pdp6_pure_detach_v1609(unsigned int,struct proc *,kword_t);

int mm_is_pinned(kword_t base)
{
        int i = find_extent(base);
        return i < 0 || MM_EXTENT_PINNED(&mm_extents[i]);
}

int mm_compact(kword_t words,kword_t alignment)
{
        (void)words;
        (void)alignment;
        return mm_extent_count == 1 ? MM_OK : MM_ERR_NOMEM;
}
int proc_pure_recover_arm_v1902(kword_t area)
{
        return area == UAREA ? 0 : -1;
}
int exec_image_full_bounded_v1391(kword_t backing,kword_t base,
    kword_t area,kword_t words)
{
        kword_t *d=(kword_t *)(unsigned long)base;
        unsigned int i;
        if (backing!=BACKING || base!=RESTORE || area!=UAREA ||
            words!=WORDS || pi_depth_v1381)
                return -1;
        for (i=020U;i<WORDS;++i)
                d[i]=i<TEXT+020U ? TEXT_PATTERN : 012345UL;
        return fail_load_v10 ? -1 : 0;
}
static void reset_v10(void)
{
        struct mm_extent e;
        kword_t *s=(kword_t *)(unsigned long)SOURCE;
        unsigned int i;
        reset_prefix_v1384();
        for (i=0;i<WORDS;++i)
                s[i]=i>=020U && i<TEXT+020U ? TEXT_PATTERN : 0UL;
        e=mm_extents[0];
        mm_extents[0].span=(PROC_UAREA_WORDS<<18U)|UAREA;
        mm_extents[0].meta=((kword_t)MM_TYPE_KERNEL_DYNAMIC<<MM_TYPE_SHIFT)|SLOT;
        mm_extents[1]=e;
        mm_extent_count=2;
        PROC_CLEAR_TRANSITION(&process_slots[SLOT]);
        proc_current_slot=0UL;
        fail_load_v10=0;
}
static int drop_v10(void)
{
        return proc_pure_mres_reclaim_v1612(WORDS,VM_PDP6_ALIGN_WORDS,0U);
}
static int wake_v10(void)
{
        PROC_SET_STATE(&process_slots[SLOT],PROC_SRUN);
        proc_sched_cursor=PROC_SCHED_SWAP_REQUEST|SLOT;
        return proc_pure_mres_service_v1612(0UL);
}
int main(void)
{
        struct proc *p=&process_slots[SLOT];
        kword_t *s=(kword_t *)(unsigned long)SOURCE;
        kword_t *d=(kword_t *)(unsigned long)RESTORE;
        kword_t *u=(kword_t *)(unsigned long)UAREA;
        kword_t target;
        unsigned int i;
        reset_v10();
        s[WORDS-1]=1UL;
        if (drop_v10()==MM_OK || mm_extent_count!=2 || PROC_TRANSITION(p) ||
            s[WORDS-1]!=1UL || VM_PDP6_BASE(p)!=SOURCE)
                return 1;
        s[WORDS-1]=0UL;
        if (drop_v10()!=MM_OK || mm_extent_count!=1 || PROC_TRANSITION(p) ||
            VM_PDP6_BASE(p) || proc_storage_expect_v30(SLOT,PROC_STORAGE_PACKED))
                return 2;
        refuse_restore_alloc=1;
        if (wake_v10() || mm_extent_count!=1 || PROC_TRANSITION(p))
                return 3;
        refuse_restore_alloc=0;
        fail_load_v10=1;
        if (wake_v10() || mm_extent_count!=1 || PROC_TRANSITION(p))
                return 4;
        fail_load_v10=0;
        if (wake_v10()!=(01000UL|SLOT) || mm_extent_count!=2 ||
            PROC_TRANSITION(p) || VM_PDP6_BASE(p)!=RESTORE)
                return 5;
        for(i=0;i<WORDS;++i)
                if (d[i]!=(i>=020U && i<TEXT+020U ? TEXT_PATTERN : 0UL))
                        return 6;
        reset_v10();
        if (drop_v10()!=MM_OK)
                return 7;
        PROC_SET_STATE(p,PROC_SRUN);
        PROC_SET_TRANSITION(p);
        target=0;
        if (mm_alloc_aligned_noreclaim(WORDS,VM_PDP6_ALIGN_WORDS,
            MM_TYPE_PROCESS,SLOT,MM_ALLOC_HIGH,&target)!=MM_OK)
                return 010;
        u[PROC_FINALIZE_OFFSET]=PROC_PURE_FULL_ESCROW_V1917(0UL,target);
        if (mm_pin(target)!=MM_OK ||
            proc_pure_mres_service_v1612(0400000UL|SLOT)==0 ||
            !PROC_TRANSITION(p))
                return 011;
        if (mm_unpin(target)!=MM_OK ||
            proc_pure_mres_service_v1612(0400000UL|SLOT)!=0 ||
            PROC_TRANSITION(p) || mm_extent_count!=1)
                return 012;
        PROC_SET_STATE(p,PROC_ZOMB);
        PROC_SET_TRANSITION(p);
        u[PROC_FINALIZE_OFFSET]=PROC_FINALIZE_MARK;
        if (pdp6_pure_detach_v1609(SLOT,p,BACKING) || mm_extent_count!=1 ||
            proc_storage_expect_v30(SLOT,PROC_STORAGE_RESIDENT))
                return 013;
#ifdef DAIMOS_TEST_RELOAD_V11
        reset_v10();
        /* Known unavailable immutable backing must keep the original RAM. */
        target = fs_memfs_service_jump;
        fs_memfs_service_jump = 0UL;
        if (drop_v10() == MM_OK || mm_extent_count != 2 ||
            PROC_TRANSITION(p) || VM_PDP6_BASE(p) != SOURCE)
                return 015;
        fs_memfs_service_jump = target;

        /* Kernel-mapped user memory and pinned extents are not victims. */
        u[PROC_FDCTL_OFFSET] |= PROC_USER_MAP_BIT;
        if (drop_v10() == MM_OK || PROC_TRANSITION(p) ||
            mm_extent_count != 2)
                return 016;
        u[PROC_FDCTL_OFFSET] &= ~PROC_USER_MAP_BIT;
        if (mm_pin(SOURCE) != MM_OK || drop_v10() == MM_OK ||
            PROC_TRANSITION(p) || mm_extent_count != 2 ||
            mm_unpin(SOURCE) != MM_OK)
                return 017;

        /* The caller and excluded owner may not be evicted. */
        proc_current_slot = SLOT;
        if (drop_v10() == MM_OK || PROC_TRANSITION(p))
                return 020;
        proc_current_slot = 0UL;
        if (proc_pure_mres_reclaim_v1612(WORDS,VM_PDP6_ALIGN_WORDS,SLOT)
            == MM_OK || PROC_TRANSITION(p))
                return 021;

        /* A non-PURE record with a zero tail is still ineligible. */
        swap_slots[SLOT].state = BACKING & PROC_SWAP_INDEX_MASK;
        if (drop_v10() == MM_OK || PROC_TRANSITION(p) ||
            mm_extent_count != 2)
                return 022;
        swap_slots[SLOT].state = BACKING;
        if (drop_v10() != MM_OK)
                return 023;
        /* Recoverable missing mount at wake may not publish a VM. */
        {
                vnode_t root = vfs_mount_root_base[0];
                vfs_mount_root_base[0] = 0UL;
                if (wake_v10() || PROC_TRANSITION(p) || mm_extent_count != 1)
                        return 024;
                vfs_mount_root_base[0] = root;
        }
        if (wake_v10() != (01000UL|SLOT) || mm_extent_count != 2)
                return 025;
#endif
        if (pi_depth_v1381 || pi_disable_count_v1381!=pi_restore_count_v1381)
                return 014;
        return 0;
}
