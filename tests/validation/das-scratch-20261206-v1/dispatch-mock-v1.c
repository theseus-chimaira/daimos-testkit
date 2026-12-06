/* Host differential test only: each separately compiled native stage
 * stays mapped in host memory. This validates the cross-module state ABI
 * and stage order, not actual target overlay replacement or peak RAM. */
#include "das_overlay_v1.h"

extern int das_layout_entry_v1(void *);
extern int das_prepare_entry_v1(void *);
extern int das_emit_entry_v1(void *);
extern int das_finish_entry_v1(void *);
extern int das_cold_entry_v1(void *);
extern int das_setup_entry_v1(void *);
const kword_t das_overlay_manifest_v1[28] = {0};

int das_overlay_open_v1(struct das_overlay_v1 *s, kword_t *path,
    const kword_t *manifest, kword_t *window, unsigned int capacity)
{
    if (s->fd >= 0 || !path || manifest != das_overlay_manifest_v1 ||
            !window || capacity != 10512U)
        return -1;
    s->fd = 3;
    s->active = 0U;
    s->busy = 0U;
    return 0;
}

int das_overlay_call_v1(struct das_overlay_v1 *s, unsigned int id,
    void *arg, int *result)
{
    int (*entry)(void *);
    if (s->fd < 0 || s->busy || s->active != (id == 5U ? 0U : id) || !arg || !result)
        return -1;
    switch (id) {
    case 0U: entry = das_layout_entry_v1; break;
    case 1U: entry = das_prepare_entry_v1; break;
    case 2U: entry = das_emit_entry_v1; break;
    case 3U: entry = das_finish_entry_v1; break;
    case 5U: entry = das_setup_entry_v1; break;
    default: return -1;
    }
    s->active = id + 1U;
    s->busy = 1U;
    *result = (*entry)(arg);
    s->busy = 0U;
    s->active = id == 5U ? 0U : id + 1U;
    return 0;
}

int das_overlay_close_v1(struct das_overlay_v1 *s)
{
    if (s->fd < 0 || s->busy)
        return -1;
    s->fd = -1;
    s->active = 0U;
    return 0;
}


int das_overlay_child_v1(struct das_overlay_v1 *s, unsigned int id,
    void *arg, int *result)
{
    unsigned int parent = s->active;
    if (s->busy != 1U || (parent != 1U && parent != 3U && parent != 4U) ||
            id != 4U || !arg || !result)
        return -1;
    s->busy = 2U;
    s->active = 5U;
    *result = das_cold_entry_v1(arg);
    s->active = parent;
    s->busy = 1U;
    return 0;
}
