/* RELOAD-only PURE experiment. PACKED means no private user extent.
 * Reuse existing backing, transition, timer escrow and storage mode.
 * No writable data survives eviction except saved kernel context.
 */
#include "proc_pure_lifecycle_v1604.h"
#include "proc_pure_admit_v1608.h"
#include "vm_pdp6.h"
#include "exec.h"
#include "mm_internal.h"
#include "mm_pure_rebase_v1381.h"
#include "fs_mres.h"
#include "dtfs.h"
#include "dtfs_media.h"
#include "d6fs_provider.h"

extern int proc_storage_expect_v30(unsigned int, unsigned int);
extern int proc_storage_publish_v30(unsigned int, unsigned int, unsigned int);
extern void proc_swap_storage_invariant_v30(void);
extern kword_t mach_pi_disable(void);
extern void mach_pi_restore(kword_t);
extern int exec_image_full_bounded_v1391(kword_t,kword_t,kword_t,kword_t);
extern int proc_pure_recover_arm_v1902(kword_t);
extern kword_t proc_swap_pressure_ticks;

#include "reload-availability.h"

#define RL_PTR(a) ((kword_t *)(unsigned long)(a))
#define RL_END(b) ((((b) >> PROC_SWAP_TEXT_SHIFT) & PROC_SWAP_TEXT_MASK) + EXEC_USER_ORIGIN)

/* PI-excluded: absent, exact sole PROCESS, or ambiguous. A missing
 * target with a foreign overlapping extent is not proof of absence. */
static int
rl_owner_v11(unsigned int slot, kword_t base, kword_t words, unsigned int pins)
{
        int i, seen = 0;
        if (mm_pure_table_v1922() != MM_OK ||
            (base && (mm_pure_range_v1922(base, words) != MM_OK ||
             (base & (VM_PDP6_ALIGN_WORDS-1UL)))))
                return -1;
        for (i = 0; i < mm_extent_count; ++i) {
                const struct mm_extent *e = &mm_extents[i];
                unsigned int type = MM_EXTENT_TYPE(e);
                kword_t b = MM_EXTENT_BASE(e);
                kword_t n = MM_EXTENT_WORDS(e);
                if (MM_EXTENT_OWNER(e) == slot &&
                    type != MM_TYPE_KERNEL_DYNAMIC && type != MM_TYPE_MODULE) {
                        if (seen || !base || b != base || n != words ||
                            type != MM_TYPE_PROCESS || MM_EXTENT_PINS(e) != pins)
                                return -1;
                        seen = 1;
                } else if (base && b < base + words && base < b + n)
                        return -1;
        }
        return seen;
}

static void
rl_publish_v11(unsigned int slot, unsigned int old, unsigned int new)
{
        if (proc_storage_publish_v30(slot, old, new))
                proc_swap_storage_invariant_v30();
}

/* Common lifecycle and backing proof for DROP and restore. */
static int
rl_prepare_v11(unsigned int slot, unsigned int mode, struct proc **pp,
    kword_t *bp, kword_t *np)
{
        struct proc *p;
        kword_t backing, words, base, *u;
        int rc;

        rc = pure_life_prepare_v1604(slot,
            mode == PROC_STORAGE_RESIDENT ? PURE_LIFE_DROP_V1610 :
                PURE_LIFE_RESTORE_V1610, &p, &backing, &words);
        if (rc != MM_OK)
                return rc;
        u = RL_PTR(PROC_UAREA_BASE(p));
        base = VM_PDP6_BASE(p);
        if ((mode == PROC_STORAGE_RESIDENT ? !base : !!base) ||
            !words || (words & (VM_PDP6_ALIGN_WORDS - 1UL)) ||
            RL_END(backing) == EXEC_USER_ORIGIN || RL_END(backing) > words ||
            u[PROC_FINALIZE_OFFSET] ||
            u[PROC_SWAP_BACKING_OFFSET] !=
                (mode == PROC_STORAGE_RESIDENT ? 0UL : backing) ||
            proc_storage_expect_v30(slot, mode) ||
            pure_admit_source_v1608(p, backing) != MM_OK)
                return MM_ERR_INVAL;
        *pp = p;
        *bp = backing;
        *np = words;
        return MM_OK;
}

/* Direct full extent release. No RAW rebase or second owner. */
static int
rl_drop_v11(unsigned int slot)
{
        struct proc *p;
        kword_t backing, words, base, *u, *scan, n, pi;
        int rc = rl_prepare_v11(slot, PROC_STORAGE_RESIDENT,
            &p, &backing, &words);
        if (rc != MM_OK)
                return rc;
        u = RL_PTR(PROC_UAREA_BASE(p));
        base = VM_PDP6_BASE(p);
        pi = mach_pi_disable();
        if (!pram_drop_available_v1926(backing,u) ||
            rl_owner_v11(slot,base,words,0U) != 1)
                goto bad;
        u[PROC_FINALIZE_OFFSET] = PROC_PURE_INPLACE_ESCROW_V1919(base,
            PROC_PURE_DROP_TAG_V1919);
        if (mm_pin(base) != MM_OK)
                goto refuse;
        if (rl_owner_v11(slot,base,words,1U) != 1)
                goto bad;
        mach_pi_restore(pi);
        scan = RL_PTR(base+RL_END(backing));
        n = words-RL_END(backing);
        while (n && !*scan++)
                --n;
        pi = mach_pi_disable();
        if (rl_owner_v11(slot,base,words,1U) != 1)
                goto bad;
        (void)mm_unpin(base);
        if (rl_owner_v11(slot,base,words,0U) != 1)
                goto bad;
        if (n || !pram_drop_available_v1926(backing,u))
                goto refuse;
        (void)mm_free(base,MM_TYPE_PROCESS,slot);
        rc = rl_owner_v11(slot,base,words,0U);
        if (rc == 0) {
                u[PROC_SWAP_BACKING_OFFSET] = backing;
                VM_PDP6_SET_BASE(p,0UL);
                rl_publish_v11(slot,PROC_STORAGE_RESIDENT,PROC_STORAGE_PACKED);
                u[PROC_FINALIZE_OFFSET] = 0;
                PROC_CLEAR_TRANSITION(p);
                mach_pi_restore(pi);
                return MM_OK;
        }
        if (rc != 1)
                goto bad;
refuse:
        if (rl_owner_v11(slot,base,words,0U) == 1) {
                u[PROC_FINALIZE_OFFSET] = 0;
                PROC_CLEAR_TRANSITION(p);
                mach_pi_restore(pi);
                return MM_ERR_NOMEM;
        }
bad:
        mach_pi_restore(pi);
        return MM_ERR_BUSY;
}

/* Source-less restore and recovery use one exact target escrow. */
static int
rl_restore_v11(unsigned int slot)
{
        struct proc *p;
        kword_t backing,words,target=0,*u,pi;
        int rc = rl_prepare_v11(slot, PROC_STORAGE_PACKED,
            &p, &backing, &words);
        if (rc != MM_OK)
                return rc;
        u = RL_PTR(PROC_UAREA_BASE(p));
        pi=mach_pi_disable();
        if (rl_owner_v11(slot,0UL,0UL,0U)!=0)
                goto bad;
        mach_pi_restore(pi);
        rc=mm_alloc_aligned_noreclaim(words,VM_PDP6_ALIGN_WORDS,
            MM_TYPE_PROCESS,slot,MM_ALLOC_HIGH,&target);
        pi=mach_pi_disable();
        if (rc!=MM_OK && !target)
                goto clean;
        u[PROC_FINALIZE_OFFSET]=PROC_PURE_FULL_ESCROW_V1917(0UL,
            target && target<=MM_HALF_MASK ? target : 1UL);
        if (rc!=MM_OK || !target || rl_owner_v11(slot,target,words,0U)!=1)
                goto bad;
        if (mm_pin(target)!=MM_OK)
                goto rollback;
        if (rl_owner_v11(slot,target,words,1U)!=1)
                goto bad;
        mach_pi_restore(pi);
        fs_zero_words(RL_PTR(target),EXEC_USER_ORIGIN);
        rc=exec_image_full_bounded_v1391(backing,target,PROC_UAREA_BASE(p),words);
        pi=mach_pi_disable();
        if (rl_owner_v11(slot,target,words,1U)!=1)
                goto bad;
        if (!rc) {
                mach_pi_restore(pi);
                fs_zero_words(RL_PTR(target+RL_END(backing)),
                    (unsigned int)(words-RL_END(backing)));
                pi=mach_pi_disable();
                if (rl_owner_v11(slot,target,words,1U)!=1)
                        goto bad;
        }
        if (mm_unpin(target)!=MM_OK)
                rc=MM_ERR_BUSY;
        if (rl_owner_v11(slot,target,words,0U)!=1)
                goto bad;
        if (rc)
                goto rollback;
        VM_PDP6_SET_BASE(p,target);
        u[PROC_SWAP_BACKING_OFFSET]=0;
        rl_publish_v11(slot,PROC_STORAGE_PACKED,PROC_STORAGE_RESIDENT);
        rc=MM_OK;
        goto clean;
rollback:
        if (rl_owner_v11(slot,target,words,0U)!=1)
                goto bad;
        (void)mm_free(target,MM_TYPE_PROCESS,slot);
        rc=MM_ERR_BUSY;
        if (rl_owner_v11(slot,target,words,0U)!=0)
                goto bad;
clean:
        if (rc && rl_owner_v11(slot,0UL,0UL,0U)!=0)
                goto bad;
        u[PROC_FINALIZE_OFFSET]=0;
        PROC_CLEAR_TRANSITION(p);
        mach_pi_restore(pi);
        return rc;
bad:
        mach_pi_restore(pi);
        return MM_ERR_BUSY;
}

/* A single exact unpinned extent may be retired by idle rollback.
 * DROP escrow names the original resident base, never a new victim. */
static int
rl_recover_v11(unsigned int slot)
{
        struct proc *p=&proc_table[slot];
        kword_t *u=RL_PTR(PROC_UAREA_BASE(p)), e=u[PROC_FINALIZE_OFFSET];
        kword_t base=VM_PDP6_BASE(p), words=VM_SPACE_WORDS(p), target;
        unsigned int state = PROC_STATE(p);
        kword_t backing = proc_swap_records[slot].state;

        if (!PROC_TRANSITION(p) || !words ||
            (words & (VM_PDP6_ALIGN_WORDS - 1UL)) || !backing ||
            (state != PROC_SLEEP && state != PROC_STOP && state != PROC_SRUN) ||
            (u[PROC_FDCTL_OFFSET] & (PROC_USER_MAP_BIT | PROC_FATAL_CLOSE_BIT)) ||
            u[PROC_SWAP_BACKING_OFFSET] != (base ? 0UL : backing))
                return -1;
        if (base) {
                if (e!=PROC_PURE_INPLACE_ESCROW_V1919(base,PROC_PURE_DROP_TAG_V1919) ||
                    proc_storage_expect_v30(slot,PROC_STORAGE_RESIDENT) ||
                    rl_owner_v11(slot,base,words,0U)!=1)
                        return -1;
        } else {
                target=e&MM_HALF_MASK;
                if (e!=PROC_PURE_FULL_ESCROW_V1917(0UL,target) ||
                    proc_storage_expect_v30(slot,PROC_STORAGE_PACKED))
                        return -1;
                if (target) {
                        int n=rl_owner_v11(slot,target,words,0U);
                        if (n==1)
                                (void)mm_free(target,MM_TYPE_PROCESS,slot);
                        if (n<0 || rl_owner_v11(slot,target,words,0U)!=0)
                                return -1;
                } else if (rl_owner_v11(slot,0UL,0UL,0U)!=0)
                        return -1;
        }
        u[PROC_FINALIZE_OFFSET]=0;
        PROC_CLEAR_TRANSITION(p);
        return 0;
}

static void
rl_arm_v11(struct proc *p)
{
        kword_t *u=RL_PTR(PROC_UAREA_BASE(p)), e;
        kword_t pi=mach_pi_disable();
        e=u[PROC_FINALIZE_OFFSET];
        if (e && !(e&PROC_FINALIZE_MARK)) {
                (void)proc_pure_recover_arm_v1902(PROC_UAREA_BASE(p));
                u[PROC_FINALIZE_OFFSET]=e;
        }
        mach_pi_restore(pi);
}

static int
rl_compact_v11(kword_t words, kword_t alignment)
{
        kword_t pi = mach_pi_disable();
        int rc = mm_pure_table_v1922();
        mach_pi_restore(pi);
        if (rc != MM_OK)
                return rc;
        rc = mm_compact(words, alignment);
        pi = mach_pi_disable();
        if (mm_pure_table_v1922() != MM_OK)
                rc = MM_ERR_INVAL;
        mach_pi_restore(pi);
        return rc;
}

int
proc_pure_mres_reclaim_v1612(kword_t words,kword_t alignment,unsigned int excluded)
{
        unsigned int slot;
        int rc;
        if (backstore_enabled || backstore_blocks || backstore_blocks_used ||
            backstore_bitmap || proc_swap_blocks_used || !proc_table || !proc_swap_records)
                return -1;
        rc=rl_compact_v11(words,alignment);
        if (rc==MM_OK || rc<MM_ERR_DESCRIPTORS)
                return rc;
        for (slot=1U;slot<proc_high_slot &&
            slot<proc_storage_runtime_v29.slots;++slot) {
                struct proc *p=&proc_table[slot];
                unsigned int state=PROC_STATE(p);
                if (slot==excluded || slot==proc_current_slot ||
                    (state!=PROC_SLEEP && state!=PROC_STOP) ||
                    PROC_TRANSITION(p) || !PROC_HAS_UAREA(p) || !PROC_UAREA_BASE(p) ||
                    !VM_PDP6_BASE(p) || !proc_swap_records[slot].state ||
                    mm_is_pinned(VM_PDP6_BASE(p)) || PROC_FINALIZE_WORD(p))
                        continue;
                PROC_SET_TRANSITION(p);
                rc=rl_drop_v11(slot);
                if (PROC_TRANSITION(p)) {
                        kword_t *u=RL_PTR(PROC_UAREA_BASE(p));
                        if (u[PROC_FINALIZE_OFFSET]) {
                                rl_arm_v11(p);
                                return MM_ERR_BUSY;
                        }
                        kword_t pi = mach_pi_disable();
                        int ok = rl_owner_v11(slot, VM_PDP6_BASE(p),
                            VM_SPACE_WORDS(p), 0U) == 1;
                        if (ok)
                                PROC_CLEAR_TRANSITION(p);
                        mach_pi_restore(pi);
                        if (!ok)
                                return MM_ERR_BUSY;
                }
                if (rc!=MM_OK)
                        continue;
                rc=rl_compact_v11(words,alignment);
                if (rc==MM_OK || rc<MM_ERR_DESCRIPTORS)
                        return rc;
        }
        return MM_ERR_NOMEM;
}

int
proc_pure_mres_service_v1612(kword_t command)
{
        unsigned int slot;
        struct proc *p;
        kword_t pi;
        int rc;
        if (proc_current_slot || !proc_table || !proc_swap_records)
                return 0;
        if (command&0400000UL) {
                slot=(unsigned int)(command&0377UL);
                if (command&~0400377UL || !slot || slot>=proc_high_slot ||
                    slot>=proc_storage_runtime_v29.slots ||
                    !PROC_HAS_UAREA(&proc_table[slot]) ||
                    !PROC_UAREA_BASE(&proc_table[slot]))
                        return -1;
                pi=mach_pi_disable();
                rc=rl_recover_v11(slot);
                mach_pi_restore(pi);
                return rc;
        }
        if (!(proc_sched_cursor&PROC_SCHED_SWAP_REQUEST))
                return 0;
        slot=(unsigned int)(proc_sched_cursor&0377UL);
        proc_sched_cursor=slot;
        if (!slot || slot>=proc_high_slot ||
            slot>=proc_storage_runtime_v29.slots)
                return 0;
        p=&proc_table[slot];
        if (PROC_STATE(p)!=PROC_SRUN || PROC_TRANSITION(p) ||
            !PROC_HAS_UAREA(p) || !PROC_UAREA_BASE(p) ||
            VM_PDP6_BASE(p) || proc_storage_expect_v30(slot,PROC_STORAGE_PACKED))
                return 0;
        PROC_SET_TRANSITION(p);
        rc=rl_restore_v11(slot);
        if (rc==MM_OK) {
                proc_sched_cursor=01000UL|slot;
                return (int)proc_sched_cursor;
        }
        if (PROC_TRANSITION(p)) {
                if (PROC_FINALIZE_WORD(p))
                        rl_arm_v11(p);
                else {
                        pi=mach_pi_disable();
                        if (rl_owner_v11(slot,0UL,0UL,0U)==0)
                                PROC_CLEAR_TRANSITION(p);
                        mach_pi_restore(pi);
                }
        }
        proc_swap_pressure_ticks=0100UL;
        return 0;
}

int
pdp6_pure_detach_v1609(unsigned int slot,struct proc *p,kword_t backing)
{
        kword_t pi,*u;
        int rc=-1;
        if (!proc_table || !proc_swap_records || !slot ||
            slot >= proc_high_slot || slot >= proc_storage_runtime_v29.slots ||
            p != &proc_table[slot] || PROC_STATE(p) == PROC_FREE ||
            !PROC_TRANSITION(p) || !PROC_HAS_UAREA(p) ||
            !PROC_UAREA_BASE(p) || VM_PDP6_BASE(p) || !VM_SPACE_WORDS(p) ||
            (VM_SPACE_WORDS(p) & (VM_PDP6_ALIGN_WORDS - 1UL)))
                return rc;
        u=RL_PTR(PROC_UAREA_BASE(p));
        pi=mach_pi_disable();
        if (backing && proc_swap_records[slot].state==backing &&
            u[PROC_SWAP_BACKING_OFFSET]==backing &&
            proc_storage_expect_v30(slot,PROC_STORAGE_PACKED)==0 &&
            !(u[PROC_FINALIZE_OFFSET]&PROC_PURE_KIND_MASK_V1919) &&
            (!(u[PROC_FINALIZE_OFFSET]&PROC_SWAP_RETRY_TAG_V1507) ||
              (u[PROC_FINALIZE_OFFSET]&PROC_FINALIZE_MARK)) &&
            rl_owner_v11(slot,0UL,0UL,0U)==0) {
                rl_publish_v11(slot,PROC_STORAGE_PACKED,PROC_STORAGE_RESIDENT);
                rc=0;
        }
        mach_pi_restore(pi);
        return rc;
}
