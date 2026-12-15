#include <assert.h>
#include "vfs_mount_policy.h"

int main(void)
{
        struct vfs_mount_policy p;
        unsigned int f;
        unsigned int i;

        assert(vfs_policy_init(&p, 0U) == -1);
        assert(vfs_policy_init(&p, 27U) == -1);
        assert(vfs_policy_init(&p, 26U) == 0);
        for (i = 0U; i < 26U; ++i) {
                assert(vfs_policy_get(&p, i, &f) == 0);
                assert(f == 0U);
        }
        assert(vfs_policy_reserve(&p, 25U,
            VFS_POLICY_RDONLY | VFS_POLICY_SWAP) == 0);
        assert(vfs_policy_get(&p, 25U, &f) == 0);
        assert(f == (VFS_POLICY_RDONLY | VFS_POLICY_SWAP));
        assert(vfs_policy_reserve(&p, 0U, VFS_POLICY_SWAP) == -1);
        assert(vfs_policy_reserve(&p, 3U, VFS_POLICY_LOGSTORE) == 0);
        assert(vfs_policy_release(&p, 3U, VFS_POLICY_SWAP) == -1);
        assert(vfs_policy_get(&p, 3U, &f) == 0);
        assert(f == VFS_POLICY_LOGSTORE);
        assert(vfs_policy_release(&p, 25U, VFS_POLICY_SWAP) == 0);
        assert(vfs_policy_toggle_readonly(&p, 25U) == 0);
        assert(vfs_policy_get(&p, 25U, &f) == 0 && f == 0U);
        assert(vfs_policy_reserve(&p, 0U, VFS_POLICY_SWAP) == 0);
        assert(vfs_policy_clear(&p, 0U) == 0);
        assert(vfs_policy_clear(&p, 3U) == 0);
        assert(p.swap == 0UL && p.logstore == 0UL);
        assert(vfs_policy_get(&p, 26U, &f) == -1);
        assert(vfs_policy_reserve(&p, 26U, 0U) == -1);
        assert(vfs_policy_init(&p, 4U) == 0);
        assert(vfs_policy_reserve(&p, 3U, VFS_POLICY_RDONLY) == 0);
        assert(vfs_policy_get(&p, 3U, &f) == 0 && f == 1U);
        return 0;
}
