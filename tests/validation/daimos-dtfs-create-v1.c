#include "dtfs.h"

int __test_exit;
kword_t *dtfs_dir;
kword_t fs_block_workspace[0200];

static kword_t dirbuf[0200];
static struct vfs_name name;
static unsigned int free_slot;
static int commit_result;
static int set_name_calls;
static int last_words_calls;
static unsigned int seen_last_words;
static int set_exec_calls;
static int seen_exec;
static int clear_calls;

int dtfs_is_root(vnode_t node) { (void)node; return 1; }
int dtfs_load(vnode_t node) { (void)node; return 0; }

int
dtfs_scan_slot(vnode_t dir, const struct vfs_name *n, unsigned int *slotp)
{
        (void)dir;
        if (n != 0)
                return -1;             /* requested name is absent */
        if (slotp != 0)
                *slotp = free_slot;
        return 0;
}

int dtfs_commit(vnode_t node) { (void)node; return commit_result; }

void
dtfs_set_name(unsigned int slot, const struct vfs_name *n)
{
        if (slot == free_slot && n == &name)
                ++set_name_calls;
}

void
dtfs_set_last_words(unsigned int slot, unsigned int words)
{
        if (slot == free_slot) {
                ++last_words_calls;
                seen_last_words = words;
        }
}

void
dtfs_set_exec(unsigned int slot, int executable)
{
        if (slot == free_slot) {
                ++set_exec_calls;
                seen_exec = executable;
        }
}

void dtfs_clear_slot(unsigned int slot) { if (slot == free_slot) ++clear_calls; }

static void
reset(void)
{
        unsigned int i;
        free_slot = 5U;
        commit_result = 0;
        set_name_calls = last_words_calls = set_exec_calls = clear_calls = 0;
        seen_last_words = 0777U;
        seen_exec = -1;
        for (i = 0U; i != 0200U; ++i)
                dirbuf[i] = 0UL;
        dtfs_dir = dirbuf;
}

static int
run_create(unsigned int mode, vnode_t *nodep)
{
        vnode_t dir;
        dir = VFS_NODE_PACKED(DTFS_PROVIDER,
            (1U << VFS_MOUNT_SHIFT) | DTFS_KIND_ROOT, 0U);
        return dtfs_create(dir, &name, mode, nodep);
}

int
main(void)
{
        vnode_t node;
        vnode_t want;

        want = VFS_NODE_PACKED(DTFS_PROVIDER, DTFS_KIND_FILE, 5U);

        reset();
        node = 0UL;
        if (run_create(0755U, &node) != 0 || node != want ||
            set_name_calls != 1 || last_words_calls != 1 ||
            seen_last_words != 0U || set_exec_calls != 1 || seen_exec != 1 ||
            clear_calls != 0)
                return 1;

        reset();
        commit_result = -1;
        if (run_create(0644U, &node) != -1 || clear_calls != 1)
                return 2;

        return 0;
}
