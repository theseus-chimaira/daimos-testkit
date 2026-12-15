/* Original scheduler assertions from the legacy MM host suite.
 * Link the actual scheduler and intrusive runqueue; no host selector.
 */
#include "proc.h"
#include "vm.h"
#include "vm_pdp6.h"
#include "proc_swap.h"

static struct proc records[8];
struct proc *proc_table = records;
unsigned int proc_slots = 8U;
unsigned int proc_high_slot = 4U;
kword_t proc_current_slot;
kword_t proc_sched_cursor;
kword_t proc_sched_deferred_ticks;
kword_t proc_runq_head;
kword_t proc_rt_owner;
kword_t proc_timer_clock;
kword_t proc_timer_next;
kword_t proc_sched_age_phase;
kword_t proc_finish_last_tick;
kword_t proc_swap_pressure_ticks;
struct proc_swap_record *proc_swap_records;
/* No event wait, timer arm or signal publication in this fixture. */
kword_t file_table;

#define check(ok, what) do { if (!(ok)) return __LINE__; } while (0)

static int
test_set_nice(unsigned int slot, int value)
{
        kword_t sched;

        if (value < PROC_NICE_MIN)
                value = PROC_NICE_MIN;
        if (value > PROC_NICE_MAX)
                value = PROC_NICE_MAX;
        sched = proc_table[slot].sched;
        sched &= ~((kword_t)PROC_NICE_MASK << PROC_NICE_SHIFT);
        sched |= (kword_t)(value + (int)PROC_NICE_BIAS) << PROC_NICE_SHIFT;
        proc_table[slot].sched = sched;
        return value;
}

static int
check_runq(unsigned int expected, const char *what)
{
        unsigned char seen[PROC_MAX_SLOTS];
        unsigned int count;
        unsigned int i;
        unsigned int slot;

        for (i = 0U; i < PROC_MAX_SLOTS; ++i)
                seen[i] = 0U;
        count = 0U;
        slot = (unsigned int)(proc_runq_head & PROC_SCHED_RH_MASK);
        while (slot != 0U) {
                check(slot < proc_slots, "runq slot out of range");
                check(!seen[slot], "runq cycle or duplicate");
                check(PROC_STATE(&proc_table[slot]) == PROC_SRUN,
                    "runq contains non-runnable process");
                seen[slot] = 1U;
                ++count;
                check(count < PROC_MAX_SLOTS, "runq does not terminate");
                slot = PROC_RUNQ_NEXT(&proc_table[slot]);
        }
        check(count == expected, what);
        return 0;
}


int
main(void)
{
        unsigned int i, slot;
        unsigned int counts[PROC_MAX_SLOTS];

        /* Equal effective priorities rotate by process-table position without
         * run-queue storage. */
        for (i = 0U; i < proc_slots; ++i) {
                proc_table[i].meta = 0UL;
                VM_SPACE_RESET(&proc_table[i]);
                proc_table[i].sched = PROC_SCHED_DEFAULT;
        }
        proc_runq_head = 0UL;
        for (i = 1U; i < 4U; ++i) {
                proc_table[i].meta = (kword_t)i;
                VM_PDP6_SET_SPACE(&proc_table[i], 02000UL,
                    020000UL + (kword_t)i * 02000UL);
                PROC_SET_STATE(&proc_table[i], PROC_SRUN);
                proc_runq_add(i);
        }
        check(check_runq(3U, "initial runnable queue") == 0, "initial runnable queue");
        proc_runq_remove(2U);
        check(check_runq(2U, "remove middle runnable") == 0, "remove middle runnable");
        proc_runq_add(2U);
        check(check_runq(3U, "reinsert runnable") == 0, "reinsert runnable");
        proc_high_slot = 4U;
        proc_current_slot = 0UL;
        proc_sched_cursor = 0UL;
        check(proc_sched_tick_select() == 1U, "RR first slot");
        check(proc_sched_tick_select() == 2U, "RR second slot");
        check(proc_sched_tick_select() == 3U, "RR third slot");
        check(proc_sched_tick_select() == 1U, "RR wrap slot");

        /* A runnable RT owner overrides ordinary cyclic/nice selection.
         * Sleeping suspends the preference without releasing ownership. */
        proc_rt_owner = 3UL;
        proc_sched_cursor = 1UL;
        check(proc_sched_resched_select() == 3U,
            "RT owner did not override normal selection");
        proc_runq_remove(3U);
        PROC_SET_STATE(&proc_table[3], PROC_SLEEP);
        check(proc_sched_resched_select() != 3U && proc_rt_owner == 3UL,
            "sleeping RT owner retained runnable preference");
        PROC_SET_STATE(&proc_table[3], PROC_SRUN);
        proc_runq_add(3U);
        proc_rt_owner = 0UL;

        /* A partial user quantum is charged once when a software reschedule
         * forces selection before the normal timer quantum expires. */
        proc_current_slot = 1UL;
        proc_sched_cursor = 0UL;
        proc_sched_deferred_ticks = 3UL;
        slot = proc_sched_resched_select();
        check(slot > 0U && slot < 4U,
            "partial quantum reschedule selection");
        check(proc_sched_deferred_ticks == 0UL,
            "partial quantum counter not cleared");

        /* Sleep age advances on the original 64-clock boundary even when
         * ordinary quanta no longer scan the whole descriptor table. */
        proc_current_slot = 0UL;
        proc_runq_remove(3U);
        proc_table[3].sched &= ~PROC_CPU_SLEEP_BITS;
        PROC_SET_STATE(&proc_table[3], PROC_SLEEP);
        proc_sched_age_phase = 0U;
        proc_sched_deferred_ticks = 63UL;
        check(proc_sched_resched_select() != 0U,
            "63-tick coarse-accounting selection");
        check(proc_sched_age_phase == 63U &&
            PROC_SLEEP_AGE(&proc_table[3]) == 0U,
            "sleep age advanced before 64 clocks");
        proc_sched_deferred_ticks = 1UL;
        check(proc_sched_resched_select() != 0U,
            "64th-tick coarse-accounting selection");
        check(proc_sched_age_phase == 0U &&
            PROC_SLEEP_AGE(&proc_table[3]) == 1U,
            "sleep age missed 64-clock boundary");
        proc_table[3].sched &= ~PROC_CPU_SLEEP_BITS;
        PROC_SET_STATE(&proc_table[3], PROC_SRUN);
        proc_runq_add(3U);

        /* Nice changes the selected priority in the expected direction. */
        proc_current_slot = 1UL;
        check(test_set_nice(1U, -10) == -10, "set negative nice");
        proc_current_slot = 2UL;
        check(test_set_nice(2U, 0) == 0, "set default nice");
        proc_current_slot = 3UL;
        check(test_set_nice(3U, 10) == 10, "set positive nice");
        proc_sched_cursor = 0UL;
        check(proc_sched_tick_select() == 1U, "negative nice not favored");

        /* The bounded recent-CPU penalty prevents the favored task from
         * monopolizing the CPU while retaining nice ordering over time. */
        for (i = 0U; i < proc_slots; ++i)
                counts[i] = 0U;
        proc_current_slot = 1UL;
        proc_sched_cursor = 0UL;
        for (i = 0U; i < 1200U; ++i) {
                slot = proc_sched_tick_select();
                check(slot > 0U && slot < proc_slots,
                    "tick selector returned invalid slot");
                ++counts[slot];
                proc_current_slot = (kword_t)slot;
        }
        check(counts[1] > counts[2] && counts[2] > counts[3],
            "nice did not order observed CPU share");

        return 0;
}
