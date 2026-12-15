#include "dtfs.h"

int __test_exit;
kword_t *dtfs_dir;
kword_t fs_block_workspace[0200];
kword_t dtfs_cache_mount;

static kword_t dirbuf[0200];
static struct vfs_name name;
static unsigned int found_slot;
static int resize_fail;
static int commit_fail;
static int clear_calls;
static int resize_calls;
static vnode_t seen_resize_node;
static int commit_calls;
static int backing_busy_v1932;
static vnode_t backing_seen_v1932;
int proc_swap_backing_busy(vnode_t node)
{
        backing_seen_v1932 = node;
        return backing_busy_v1932;
}


int dtfs_is_root(vnode_t node) { (void)node; return 1; }
int dtfs_load(vnode_t node) { (void)node; return 0; }

int
dtfs_scan_slot(vnode_t dir, const struct vfs_name *n, unsigned int *slotp)
{
        (void)dir;
        if (n != &name || slotp == 0)
                return -1;
        *slotp = found_slot;
        return 0;
}

int
dtfs_resize(vnode_t node, unsigned int words)
{
        ++resize_calls;
        seen_resize_node = node;
        if (words != 0U)
                return -1;
        return resize_fail ? -1 : 0;
}

void dtfs_clear_slot(unsigned int slot) { if (slot == found_slot) ++clear_calls; }

int
dtfs_commit(vnode_t node)
{
        (void)node;
        ++commit_calls;
        return commit_fail ? -1 : 0;
}

static vnode_t
root_node(void)
{
        return VFS_NODE_PACKED(DTFS_PROVIDER,
            (1U << VFS_MOUNT_SHIFT) | DTFS_KIND_ROOT, 0U);
}

static vnode_t
file_node(void)
{
        return VFS_NODE_PACKED(DTFS_PROVIDER,
            (1U << VFS_MOUNT_SHIFT) | DTFS_KIND_FILE, found_slot);
}

static void
reset(void)
{
        unsigned int i;
        found_slot = 5U;
        resize_fail = commit_fail = 0;
        backing_busy_v1932 = 0;
        backing_seen_v1932 = 0;
        clear_calls = resize_calls = commit_calls = 0;
        seen_resize_node = 0UL;
        dtfs_cache_mount = 7UL;
        for (i = 0U; i != 0200U; ++i)
                dirbuf[i] = 0UL;
        dtfs_dir = dirbuf;
        dirbuf[0123U + found_slot * 2U] = 0111UL;
        dirbuf[0124U + found_slot * 2U] = 0222UL;
}

int
main(void)
{
        vnode_t root;

        root = root_node();

        reset();
        if (dtfs_unlink(root, &name) != 0 || resize_calls != 1 ||
            seen_resize_node != file_node() || clear_calls != 1 || commit_calls != 1)
                return 1;

        reset();
        resize_fail = 1;
        if (dtfs_unlink(root, &name) != -1 || clear_calls != 0 || commit_calls != 0)
                return 6;
        reset();
        backing_busy_v1932 = 1;
        if (dtfs_unlink(root, &name) != -1 || backing_seen_v1932 != file_node() ||
            resize_calls || clear_calls || commit_calls)
                return 7;
        return 0;
}
