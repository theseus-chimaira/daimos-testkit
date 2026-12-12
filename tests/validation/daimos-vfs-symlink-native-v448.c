#include "vfs.h"

int __test_exit;
extern kword_t vfs_mount_target_base, vfs_mount_root_base;
extern kword_t symlink_test_operation, symlink_test_argument_e;
extern kword_t symlink_test_output;

extern kword_t vfs_mount_policy, file_table;
extern kword_t mutation_calls_v26, mutation_args_v26[4];
extern kword_t mutation_provider_v26, mutation_result_v26, mutation_busy_v26;
static kword_t targets[4], roots[4], fds[041];
#define DIR_NODE ((((kword_t)4U) << 30) | (((kword_t)1U) << 18) | 2U)

int main(void)
{
        struct vfs_name name;
        kword_t target[3];
        vnode_t node;
        unsigned int i;

        vfs_mount_target_base = (kword_t)(unsigned long)targets;
        vfs_mount_root_base = (kword_t)(unsigned long)roots;
        name.chars = 3U;
        for (i = 0; i < VFS_NAME_WORDS; ++i) name.words[i] = 0;
        target[0] = 1U;
        target[1] = 0123456U;
        target[2] = 0;
        node = 0;
        symlink_test_operation = 0;
        symlink_test_argument_e = 0777;
        symlink_test_output = 0;
        if (vfs_symlink(DIR_NODE, &name, target, &node)) return 2;
        if (symlink_test_operation != 010U) return 3;
        if (symlink_test_argument_e != 0) return 4;
        if (symlink_test_output != (kword_t)(unsigned long)target) return 5;
        if (node == 0) return 6;
        {
                vnode_t first = DIR_NODE | (1UL << 24);
                vnode_t second = DIR_NODE | (2UL << 24);
                kword_t before;
                roots[0] = first;
                roots[1] = second;
                file_table = (kword_t)(unsigned long)fds;
                fds[040] = 022UL << 9;
                vfs_mount_policy = 2;
                before = mutation_calls_v26;
                if (vfs_readonly(first) || !vfs_readonly(second)) return 7;
                if (vfs_symlink(second, &name, target, &node) != -1) return 8;
                if (vfs_create(second, &name, 0777, &node) != -1) return 9;
                if (vfs_rename(first, &name, second, &name) != -1) return 10;
                if (vfs_rename(second, &name, first, &name) != -1) return 11;
                if (vfs_chmod(second, 0777) != -1) return 12;
                if (vfs_unlink(second, &name) != -1) return 13;
                if (mutation_calls_v26 != before) return 14;
                if (vfs_create(first, &name, 0777, &node)) return 15;
                if (mutation_args_v26[0] != first || mutation_args_v26[1] != (kword_t)(unsigned long)&name ||
                    mutation_args_v26[2] != 0755 || node != ((1UL << 24) | 0123) || mutation_provider_v26 != 4) return 16;
                if (vfs_rename(first, &name, first, &name) || symlink_test_operation != 012 ||
                    mutation_args_v26[2] != first || mutation_args_v26[3] != (kword_t)(unsigned long)&name) return 17;
                if (vfs_utime(first, 012345670123UL) || symlink_test_operation != 014 ||
                    mutation_args_v26[1] != 0100001 || mutation_args_v26[2] != 012345670123UL) return 18;
                mutation_result_v26 = -5;
                node = 0777;
                if (vfs_symlink(first, &name, target, &node) != -5 || node != 0777) return 19;
                if (vfs_chmod(first, 0711) != -5 || mutation_args_v26[1] != 0711) return 20;
                mutation_result_v26 = 0;
                before = mutation_calls_v26;
                mutation_busy_v26 = 1;
                if (vfs_truncate(first, 0123) != -1 || mutation_calls_v26 != before) return 21;
                mutation_busy_v26 = 0;
                if (vfs_truncate(first, 0123) || symlink_test_operation != 013 || mutation_args_v26[1] != 0123) return 22;
                if (vfs_write_words(first, 4, target, 3) || symlink_test_operation != 016 ||
                    mutation_args_v26[1] != 4 || mutation_args_v26[2] != (kword_t)(unsigned long)target || mutation_args_v26[3] != 3) return 23;
        }
        return 0;
}
