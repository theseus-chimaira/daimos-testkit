/* Native ABI and mapping lifetime oracle for the optional service split. */
#define CONTROL 012345670101UL
#define CHECK(x, n) do { if (!(x)) return (n); } while (0)
extern unsigned long test_area_v7[], test_uarea_v7[];
extern unsigned long test_args_v7[], test_cred_v7, test_mapping_v7;
extern unsigned long test_calls_v7, test_service_v7, backstore_enabled;
extern int test_result_v7;
extern int test_logctl_v7(int op, unsigned long arg, unsigned int addr);
extern int test_storagectl_v7(int mask);
extern int test_dtc_read_v7(unsigned int unit, unsigned int block, unsigned int addr);
extern int test_dtc_write_v7(unsigned int unit, unsigned int block, unsigned int addr);
extern void test_bind_v7(void);
extern int test_dtfs_mount_v20261210_16(unsigned int dev, unsigned int path, unsigned int flags);
extern int test_d6fs_mount_v20261210_16(unsigned int handoff, unsigned int path, unsigned int flags);
extern int test_d6fs_rawread_v20261210_16(unsigned int block, unsigned int addr);
extern void test_bind_fs_v20261210_16(void);
extern unsigned long vfs_namespace_root, vfs_mount_policy;
extern int test_stat_type_v20261210_16;
extern unsigned long test_op_v20261210_16, test_provider_v20261210_16;
extern int native_sys_chmod(unsigned int path, unsigned long mode);
extern int test_utime_v21(unsigned int path, unsigned long stamp);
extern int test_chown_v21(unsigned int path, unsigned long uid, unsigned long gid);
extern int test_memfs_mount_v21(unsigned int path, unsigned long words, unsigned long flags);
extern unsigned long test_owner_v21;
extern int test_map_first_v23(unsigned long a, unsigned long b);
extern int test_map_pair_v23(unsigned long a, unsigned long b);
extern int test_map_second_v23(unsigned long a, unsigned long b);
extern int test_record_map_v23(unsigned long fd, unsigned long a, unsigned long count);
extern int test_read_mapped_v33(unsigned long fd, unsigned long a, unsigned long count);
extern int test_write_mapped_v33(unsigned long fd, unsigned long a, unsigned long count);
extern int test_tty_read_v33(unsigned long fd, unsigned long a, unsigned long count);
extern int test_pipe_read_v33(unsigned long fd, unsigned long a, unsigned long count);
extern unsigned long test_remap_v33, vm_pdp6_apr;
static int
mapped(void)
{
        return test_mapping_v7 == (CONTROL | 2UL) && test_uarea_v7[024] == CONTROL;
}
static int
unmapped(void)
{
        return test_uarea_v7[024] == CONTROL;
}
int
main(void)
{
        unsigned long before;
        unsigned long base = (unsigned long)test_area_v7;
        test_uarea_v7[024] = CONTROL;
        test_cred_v7 = 0;
        CHECK(test_storagectl_v7(1) == 0 && backstore_enabled == 1, 1);
        CHECK(test_storagectl_v7(3) == -1 && backstore_enabled == 1, 2);
        CHECK(test_storagectl_v7(2) == -1 && backstore_enabled == 0, 3);
        CHECK(test_logctl_v7(0, 0, 020) == 0 && test_area_v7[020] == (unsigned long)-1, 4);
        CHECK(test_logctl_v7(3, 0, 020) == 0 && test_area_v7[020] == (unsigned long)-1, 5);
        CHECK(test_logctl_v7(1, 0, 020) == -1 && unmapped(), 6);
        CHECK(test_dtc_read_v7(0, 0, 020) == -1 && unmapped(), 7);
        CHECK(test_calls_v7 == 0, 8);
        test_bind_v7();
        CHECK(test_storagectl_v7(3) == 0 && backstore_enabled == 1 &&
            test_args_v7[0] == 2 && test_args_v7[4] == 6 && unmapped(), 9);
        CHECK(test_logctl_v7(0, 0, 020) == 0 && mapped() &&
            test_area_v7[020] == 0101 && test_area_v7[021] == 0102 &&
            test_area_v7[022] == 0103, 10);
        CHECK(test_logctl_v7(3, 2, 020) == 0 && mapped() &&
            test_area_v7[020] == 0104 && test_args_v7[0] == 2 && test_args_v7[3] == 1, 11);
        CHECK(test_logctl_v7(1, 0123, 01600) == 0 && mapped() &&
            test_service_v7 == 1 && test_args_v7[0] == 0123 &&
            test_args_v7[1] == base + 01600 && test_args_v7[4] == 2, 12);
        test_result_v7 = -5;
        CHECK(test_logctl_v7(2, 0124, 020) == -5 && mapped() && test_args_v7[4] == 3, 13);
        CHECK(test_logctl_v7(010, 0, 020) == -5 && mapped() &&
            test_args_v7[0] == base + 020 && test_args_v7[4] == 4, 14);
        CHECK(test_logctl_v7(7, 0777, 0) == -5 && unmapped() &&
            test_mapping_v7 == CONTROL && test_args_v7[0] == 0777 && test_args_v7[4] == 5, 15);
        CHECK(test_logctl_v7(4, 3, 020) == -5 && mapped() && test_service_v7 == 2 &&
            test_args_v7[0] == 3 && test_args_v7[1] == base + 020 &&
            test_args_v7[2] == 0200 && test_args_v7[3] == (unsigned long)-1, 16);
        CHECK(test_logctl_v7(5, 1, 0) == -5 && unmapped() && test_args_v7[3] == 01400, 17);
        CHECK(test_logctl_v7(6, 1, 0) == -5 && unmapped() && test_args_v7[3] == 0400, 18);
        CHECK(test_dtc_read_v7(2, 0123, 01600) == -5 && mapped() &&
            test_service_v7 == 3 && test_args_v7[0] == 2 &&
            test_args_v7[1] == 0123 && test_args_v7[2] == base + 01600, 19);
        CHECK(test_dtc_write_v7(3, 0124, 020) == -5 && mapped() && test_service_v7 == 4, 20);
        before = test_calls_v7;
        CHECK(test_logctl_v7(1, 0, 01601) == -1 && unmapped(), 21);
        CHECK(test_logctl_v7(0, 0, 01776) == -1 && unmapped(), 22);
        CHECK(test_logctl_v7(4, 0, 0) == -1 && unmapped(), 23);
        CHECK(test_dtc_read_v7(0, 0, 01601) == -1 && unmapped(), 24);
        CHECK(test_logctl_v7(-1, 0, 020) == -1 && unmapped(), 25);
        CHECK(test_logctl_v7(011, 0, 020) == -1 && unmapped(), 26);
        test_cred_v7 = 1UL << 18;
        CHECK(test_logctl_v7(0, 0, 020) == -1 && unmapped(), 27);
        CHECK(test_logctl_v7(4, 0, 020) == -1 && unmapped(), 28);
        CHECK(test_dtc_write_v7(0, 0, 020) == -1 && unmapped(), 29);
        CHECK(test_storagectl_v7(0) == -1 && backstore_enabled == 1, 30);
        CHECK(test_calls_v7 == before, 31);
        CHECK(test_dtc_read_v7(0, 0, 020) == -5 && mapped(), 32);
        test_cred_v7 = 0;
        before = test_calls_v7;
        CHECK(test_dtfs_mount_v20261210_16(030,040,1) == -1 && unmapped(), 33);
        CHECK(test_d6fs_mount_v20261210_16(020,040,1) == -1 && unmapped(), 34);
        CHECK(test_d6fs_rawread_v20261210_16(7,020) == -1 && unmapped() && test_calls_v7 == before, 35);
        test_bind_fs_v20261210_16();
        test_area_v7[030] = 011;
        test_area_v7[031] = 0174445661744UL;
        test_area_v7[032] = 0644327000000UL; /* TC7 and blanks */
        test_area_v7[040] = 0123;
        test_result_v7 = -5;
        CHECK(test_dtfs_mount_v20261210_16(030,040,1) == -5 && unmapped() &&
            test_service_v7 == 6 && test_args_v7[0] == 7 && test_args_v7[1] == 060102000007UL &&
            test_args_v7[2] == 1, 36);
        CHECK(test_d6fs_mount_v20261210_16(020,040,1) == -5 && mapped() &&
            test_op_v20261210_16 == 022 && test_provider_v20261210_16 == 6 &&
            test_args_v7[0] == base + 020 && test_args_v7[1] == 060102000007UL && test_args_v7[2] == 1, 37);
        CHECK(test_d6fs_rawread_v20261210_16(7,01600) == -5 && mapped() &&
            test_op_v20261210_16 == 026 && test_provider_v20261210_16 == 6 &&
            test_args_v7[0] == vfs_namespace_root && test_args_v7[1] == 7 && test_args_v7[2] == base + 01600, 38);
        before = test_calls_v7;
        CHECK(test_d6fs_rawread_v20261210_16(7,01601) == -1 && unmapped(), 39);
        vfs_mount_policy = 0;
        CHECK(test_d6fs_rawread_v20261210_16(7,020) == -1 && unmapped(), 40);
        vfs_mount_policy = 1;
        vfs_namespace_root = 040101000000UL;
        CHECK(test_d6fs_rawread_v20261210_16(7,020) == -1 && unmapped(), 41);
        vfs_namespace_root = 060101000000UL;
        CHECK(test_d6fs_mount_v20261210_16(01763,040,1) == -1 && unmapped(), 42);
        test_stat_type_v20261210_16 = 2;
        CHECK(test_d6fs_mount_v20261210_16(020,040,1) == -1 && unmapped(), 43);
        test_stat_type_v20261210_16 = -1;
        CHECK(test_d6fs_mount_v20261210_16(020,040,1) == -1 && unmapped(), 44);
        test_stat_type_v20261210_16 = 1;
        CHECK(test_d6fs_mount_v20261210_16(020,041,1) == -1 && unmapped(), 45);
        CHECK(test_dtfs_mount_v20261210_16(030,041,1) == -1 && unmapped(), 46);
        CHECK(test_dtfs_mount_v20261210_16(030,040,032) == -1 && unmapped(), 47);
        test_area_v7[032] = 0644330000000UL; /* outside DTC0..7 */
        CHECK(test_dtfs_mount_v20261210_16(030,040,1) == -1 && unmapped(), 48);
        test_cred_v7 = 1UL << 18;
        CHECK(test_dtfs_mount_v20261210_16(030,040,1) == -1 && unmapped(), 49);
        CHECK(test_d6fs_mount_v20261210_16(020,040,1) == -1 && unmapped(), 50);
        CHECK(test_d6fs_rawread_v20261210_16(7,020) == -1 && unmapped(), 51);
        CHECK(test_calls_v7 == before, 52);
        CHECK(native_sys_chmod(040, 0765) == -5 && unmapped() &&
            test_service_v7 == 7 && test_args_v7[0] == 060102000007UL && test_args_v7[1] == 0765, 53);
        CHECK(test_utime_v21(040, 012345670123UL) == -5 && unmapped() &&
            test_service_v7 == 010 && test_args_v7[1] == 012345670123UL, 54);
        before = test_calls_v7;
        CHECK(test_chown_v21(040, 1, 2) == -1 && unmapped(), 55);
        CHECK(test_memfs_mount_v21(040, 02000, 1) == -1 && unmapped(), 56);
        test_owner_v21 = 2;
        CHECK(native_sys_chmod(040, 0777) == -1 && unmapped(), 57);
        CHECK(test_utime_v21(040, 0) == -1 && unmapped() && test_calls_v7 == before, 58);
        test_cred_v7 = 0;
        CHECK(test_chown_v21(040, 3, 4) == -5 && unmapped() &&
            test_service_v7 == 011 && test_args_v7[0] == 060102000007UL &&
            test_args_v7[1] == 3 && test_args_v7[2] == 4, 59);
        CHECK(test_memfs_mount_v21(040, 02000, 1) == -5 && unmapped() &&
            test_provider_v20261210_16 == 4 && test_op_v20261210_16 == 023 &&
            test_args_v7[0] == 060102000007UL && test_args_v7[1] == 02000 && test_args_v7[2] == 1, 60);
        before = test_calls_v7;
        CHECK(native_sys_chmod(041, 0777) == -1 && unmapped(), 61);
        CHECK(test_utime_v21(041, 0) == -1 && unmapped(), 62);
        CHECK(test_chown_v21(041, 3, 4) == -1 && unmapped(), 63);
        CHECK(test_memfs_mount_v21(041, 02000, 1) == -1 && unmapped() && test_calls_v7 == before, 64);
        CHECK(test_map_first_v23(040, 012345670123UL) == -5 && mapped() &&
            test_args_v7[0] == base + 040 && test_args_v7[1] == 012345670123UL, 65);
        CHECK(test_map_pair_v23(040, 041) == -5 && mapped() &&
            test_args_v7[0] == base + 040 && test_args_v7[1] == base + 041, 66);
        CHECK(test_map_second_v23(0100003UL, 041) == -5 && mapped() &&
            test_args_v7[0] == 0100003UL && test_args_v7[1] == base + 041, 67);
        before = test_calls_v7;
        CHECK(test_map_first_v23(017, 0) == -1 && unmapped(), 68);
        CHECK(test_map_pair_v23(040, 02000) == -1 && unmapped(), 69);
        CHECK(test_map_pair_v23(017, 040) == -1 && unmapped(), 70);
        CHECK(test_map_second_v23(3, 02000) == -1 && unmapped() && test_calls_v7 == before, 71);
        CHECK(test_record_map_v23(3, 01777, 02000001UL) == -5 && mapped() &&
            test_args_v7[0] == 3 && test_args_v7[1] == base + 01777 && test_args_v7[2] == 02000001UL, 72);
        before = test_calls_v7;
        CHECK(test_record_map_v23(3, 01777, 02000002UL) == -1 && unmapped(), 73);
        CHECK(test_record_map_v23(3, 040, 02000040UL) == -1 && unmapped() && test_calls_v7 == before, 74);
        CHECK(test_read_mapped_v33(0100003UL, 040, 01000002UL) == -5 && mapped() &&
            test_service_v7 == 012 && test_args_v7[0] == 0100003UL &&
            test_args_v7[1] == base + 040 && test_args_v7[2] == 2, 75);
        CHECK(test_write_mapped_v33(3, 040, 4) == -5 && mapped() &&
            test_args_v7[0] == 3 && test_args_v7[1] == base + 040 && test_args_v7[2] == 4, 76);
        before = test_calls_v7;
        CHECK(test_write_mapped_v33(3, 040, 01000001UL) == -1 && unmapped() &&
            test_calls_v7 == before, 77);
        CHECK(test_read_mapped_v33(3, 017, 1) == -1 && unmapped() && test_calls_v7 == before, 78);
        CHECK(test_pipe_read_v33(3, 017, 4) == -1 && unmapped() && test_calls_v7 == before, 79);
        CHECK(test_tty_read_v33(3, 040, 077) == -5 && unmapped() &&
            test_mapping_v7 == CONTROL && test_args_v7[2] == 025, 80);
        test_result_v7 = 0;
        CHECK(test_pipe_read_v33(3, 040, 077) == 0 && unmapped() &&
            test_mapping_v7 == CONTROL && test_args_v7[2] == 010, 81);
        test_result_v7 = 2;
        test_remap_v33 = 1;
        test_area_v7[040] = 0777;
        CHECK(test_pipe_read_v33(3, 040, 077) == 2 && unmapped() &&
            test_mapping_v7 == CONTROL && test_args_v7[2] == 010 &&
            test_area_v7[040] == 0777 && test_area_v7[0140] == 012345670123UL &&
            test_area_v7[0141] == (unsigned long)-1, 82);
        vm_pdp6_apr = base;
        test_remap_v33 = 0;
        CHECK(test_tty_read_v33(3, 040, 2) == 2 && unmapped() &&
            test_mapping_v7 == CONTROL && test_args_v7[2] == 2 &&
            test_area_v7[040] == 012345670123UL && test_area_v7[041] == (unsigned long)-1, 83);
        return 0;
}
