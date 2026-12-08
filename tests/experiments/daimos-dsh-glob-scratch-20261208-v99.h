/* Extra typed views for the private V99 transient union. The existing
 * 48-word object and its input/RUN views retain their size and offsets. */
struct dsh_glob_scratch_v99 {
        union {
                kword_t path[U_PATH_WORDS];
                struct vfs_dirent ent;
        } io;
        union {
                struct vfs_stat stat;
                struct {
                        struct dsh_s6 name;
                        struct dsh_s6 next;
                } pair;
        } item;
};
