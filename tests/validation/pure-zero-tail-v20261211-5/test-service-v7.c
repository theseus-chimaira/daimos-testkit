/* Native MRES integration tests with the existing V5 fixture. */
unsigned int proc_high_slot = SLOT + 1U;
kword_t proc_sched_cursor;
kword_t proc_swap_pressure_ticks;
static unsigned int recovery_armed_v7;

extern int proc_pure_mres_reclaim_v1612(kword_t, kword_t, unsigned int);
extern int proc_pure_mres_service_v1612(kword_t);
extern int pdp6_pure_detach_v1609(unsigned int, struct proc *, kword_t);

int mm_is_pinned(kword_t base)
{
        int i = find_extent(base);
        return i < 0 || MM_EXTENT_PINNED(&mm_extents[i]);
}

int mm_compact(kword_t words, kword_t alignment)
{
        (void)words;
        (void)alignment;
        /* Controlled pressure: require all private words to be released. */
        return mm_extent_count == 1 ? MM_OK : MM_ERR_NOMEM;
}

int proc_pure_recover_arm_v1902(kword_t area)
{
        if (area != UAREA)
                return -1;
        ++recovery_armed_v7;
        return 0;
}

int exec_image_prefix_backing_v1386(kword_t backing, kword_t base,
    kword_t area, kword_t prefix)
{
        (void)backing;
        (void)base;
        (void)area;
        (void)prefix;
        return -1; /* zero-tail wake must never take prefix restore */
}

int exec_image_full_bounded_v1391(kword_t backing, kword_t base,
    kword_t area, kword_t words)
{
        return load_v5(backing, base, area, words);
}

static int reclaim_v7(void)
{
        struct proc *p = &process_slots[SLOT];

        PROC_CLEAR_TRANSITION(p);
        proc_current_slot = 0UL;
        return proc_pure_mres_reclaim_v1612(WORDS, VM_PDP6_ALIGN_WORDS, 0U);
}

static int wake_v7(void)
{
        PROC_SET_STATE(&process_slots[SLOT], PROC_SRUN);
        proc_sched_cursor = PROC_SCHED_SWAP_REQUEST | SLOT;
        return proc_pure_mres_service_v1612(0UL);
}

int main(void)
{
        struct proc *p = &process_slots[SLOT];
        kword_t *u = (kword_t *)(unsigned long)UAREA;
        kword_t *source = (kword_t *)(unsigned long)SOURCE;
        kword_t *dest = (kword_t *)(unsigned long)RESTORE;
        kword_t target;
        unsigned int i;
        int rc;

        rc = direct_leaf_main_v7();
        if (rc)
                return rc;
        reset_zero_v5();
        if (reclaim_v7() != MM_OK || mm_extent_count != 1 ||
            PROC_TRANSITION(p) || VM_PDP6_BASE(p) ||
            !(PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5))
                return 0601;

        /* Loader and allocation refusals must not publish READY_ONCE. */
        refuse_restore_alloc = 1;
        if (wake_v7() || PROC_TRANSITION(p) || mm_extent_count != 1)
                return 0602;
        refuse_restore_alloc = 0;
        fail_load_v5 = 1;
        if (wake_v7() || PROC_TRANSITION(p) || mm_extent_count != 1)
                return 0603;
        fail_load_v5 = 0;
        if (wake_v7() != (int)(01000UL | SLOT) ||
            VM_PDP6_BASE(p) != RESTORE || PROC_TRANSITION(p) ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_RESIDENT))
                return 0604;
        for (i = 0; i < WORDS; ++i)
                if (dest[i] != (i >= 020U && i < ZERO_END_V5 ?
                    TEXT_PATTERN : 0UL))
                        return 0605;

        /* Nonzero tail remains an ordinary RAW owner. */
        reset_zero_v5();
        source[WORDS-1] = 1UL;
        if (reclaim_v7() == MM_OK || PROC_TRANSITION(p) ||
            mm_extent_count != 2 || source[WORDS-1] != 1UL ||
            (PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5))
                return 0610;

        /* Existing idle recovery recognizes target-only escrow and
         * refuses to consume an outstanding pin. */
        reset_zero_v5();
        if (reclaim_v7() != MM_OK)
                return 0620;
        PROC_SET_STATE(p, PROC_SRUN);
        PROC_SET_TRANSITION(p);
        target = 0UL;
        if (mm_alloc_aligned_noreclaim(WORDS, VM_PDP6_ALIGN_WORDS,
            MM_TYPE_PROCESS, SLOT, MM_ALLOC_HIGH, &target) != MM_OK)
                return 0621;
        u[PROC_FINALIZE_OFFSET] = PROC_PURE_FULL_ESCROW_V1917(0UL, target);
        if (mm_pin(target) != MM_OK ||
            proc_pure_mres_service_v1612(0400000UL | SLOT) == 0 ||
            !PROC_TRANSITION(p) || mm_extent_count != 2)
                return 0622;
        if (mm_unpin(target) != MM_OK ||
            proc_pure_mres_service_v1612(0400000UL | SLOT) ||
            PROC_TRANSITION(p) || mm_extent_count != 1 ||
            u[PROC_FINALIZE_OFFSET])
                return 0623;

        /* Real MRES terminal entry, no reload of dead process. */
        PROC_SET_STATE(p, PROC_ZOMB);
        PROC_SET_TRANSITION(p);
        u[PROC_FINALIZE_OFFSET] = PROC_FINALIZE_MARK;
        if (pdp6_pure_detach_v1609(SLOT, p, BACKING) != MM_OK ||
            mm_extent_count != 1 ||
            (PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5) ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_RESIDENT))
                return 0630;
        /* A missing RAW extent without the committed length-zero bit
         * is corruption, not an ordinary zero-tail owner. */
        reset_zero_v5();
        source[WORDS-1] = 1UL;
        (void)reclaim_v7();
        if (mm_extent_count != 2 || PROC_TRANSITION(p))
                return 0631;
        if (mm_free(MM_EXTENT_BASE(&mm_extents[1]),
            MM_TYPE_PACKED_PROCESS, SLOT) != MM_OK)
                return 0632;
        if (wake_v7() || VM_PDP6_BASE(p) || !PROC_TRANSITION(p))
                return 0633;
        /* An empty suffix with an unexpected user owner must not be
         * retired by terminal teardown. */
        reset_zero_v5();
        if (reclaim_v7() != MM_OK)
                return 0640;
        target = 0UL;
        if (mm_alloc_aligned_noreclaim(WORDS, VM_PDP6_ALIGN_WORDS,
            MM_TYPE_PROCESS, SLOT, MM_ALLOC_HIGH, &target) != MM_OK)
                return 0641;
        PROC_SET_STATE(p, PROC_ZOMB);
        PROC_SET_TRANSITION(p);
        u[PROC_FINALIZE_OFFSET] = PROC_FINALIZE_MARK;
        if (pdp6_pure_detach_v1609(SLOT, p, BACKING) == MM_OK ||
            !(PROC_CRED_WORD(p) & PROC_PURE_ZERO_TAIL_V20261211_5) ||
            mm_extent_count != 2 ||
            proc_storage_expect_v30(SLOT, PROC_STORAGE_PACKED))
                return 0642;
        return 0;
}
