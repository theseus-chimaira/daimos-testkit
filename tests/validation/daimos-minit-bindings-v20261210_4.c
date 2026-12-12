/* Exercise the exact C boot binding leaves with controlled exports. */
#include <assert.h>
#include <stdio.h>
#include "monitorfs.h"
#define KINIT_HALF_MASK 0777777UL
static kword_t mfsdev_present;
kword_t mfsdev_names[MONITORFS_DEV_COUNT];
static unsigned int resolved;
static unsigned int installs;
static kword_t
sixbit(const char *s)
{
        kword_t n = 0;
        unsigned int i;
        for (i = 0; i < 6; ++i)
                n = (n << 6) | (unsigned int)(s[i] - ' ');
        return n;
}
#undef SIXBIT
#define SIXBIT(s) sixbit(s)
static unsigned int
minit_install(kword_t name)
{
        assert(name == sixbit("MFS   "));
        ++installs;
        return 01000U;
}
static unsigned int
minit_export(kword_t name, unsigned int base, unsigned int index)
{
        assert(name == sixbit("MFS   "));
        assert(base == 01000U && index == resolved++);
        return base + index + 1U;
}
kword_t mfsdev_lookup_entry_v16, mfsdev_readdir_entry_v16;
kword_t mfsdev_stat_entry_v16, mfsdev_readchar_entry_v16;
kword_t mfsproc_lookup_entry_v16, mfsproc_readdir_entry_v16;
kword_t mfsproc_stat_entry_v16, mfsproc_read_words_entry_v16;
kword_t mfsproc_format_slot_entry_v16;
#include "minit-bindings-actual-v20261210_4.c"
int
main(void)
{
        static const char *names[] = {
            "CTY0  ", "CLK0  ", "PTR0  ", "PTP0  ", "CR0   ",
            "CP0   ", "DCS0  ", "GE0   ", "DPY0  ", "TTY0  ",
            "WCNSLS", "OCNSLS", "DTC0  ", "MTC0  ", "DSK0  ",
            "SLV0  ", "D6SET0", "DRM0  ", "LPT0  ", "TTYDPY"};
        kword_t *slots[] = {&mfsdev_lookup_entry_v16,
            &mfsdev_readdir_entry_v16, &mfsdev_stat_entry_v16,
            &mfsdev_readchar_entry_v16, &mfsproc_lookup_entry_v16,
            &mfsproc_readdir_entry_v16, &mfsproc_stat_entry_v16,
            &mfsproc_read_words_entry_v16, &mfsproc_format_slot_entry_v16};
        unsigned int i, j;
        assert(sizeof(names)/sizeof(names[0]) == MONITORFS_DEV_COUNT);
        for (j = 0; j <= MONITORFS_DEV_COUNT; ++j) {
                mfsdev_present = j < MONITORFS_DEV_COUNT ? 1UL << j :
                    (1UL << MONITORFS_DEV_COUNT) - 1UL;
                for (i = 0; i < MONITORFS_DEV_COUNT; ++i)
                        mfsdev_names[i] = 012345UL;
                mfsdev_minit();
                for (i = 0; i < MONITORFS_DEV_COUNT; ++i)
                        assert(mfsdev_names[i] == ((mfsdev_present & (1UL << i)) ?
                            sixbit(names[i]) : 012345UL));
        }
        for (i = 0; i < 9; ++i) *slots[i] = 0263740123456UL;
        mfsdev_install_minit();
        assert(installs == 1 && resolved == 9);
        for (i = 0; i < 9; ++i)
                assert(*slots[i] == (0263740000000UL | (01001U + i)));
        puts("MINIT bindings: 20 names, all-present mask, nine exports, patch LH preservation PASS");
        return 0;
}
