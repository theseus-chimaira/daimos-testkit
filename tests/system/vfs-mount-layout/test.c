#include <assert.h>
#include "vfs_mount_layout.h"

int
main(void)
{
        struct vfs_mount_layout l;
        unsigned int n;

        assert(vfs_mount_layout(0U, &l) == -1);
        assert(vfs_mount_layout(27U, &l) == -1);
        assert(vfs_mount_layout(4U, 0) == -1);
        for (n = 1U; n <= 26U; ++n) {
                assert(vfs_mount_layout(n, &l) == 0);
                assert(l.capacity == n);
                assert(l.target_off == 0U);
                assert(l.root_off == n);
                assert(l.reader_off == 2U * n);
                assert(l.media_off == 3U * n);
                assert(l.shape_off == 4U * n);
                assert(l.extent_off == 5U * n);
                assert(l.total_words == 6U * n);
        }
        return 0;
}
