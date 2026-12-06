/* Exercise a live parent continuation across complete window replacement. */
#include "das_overlay_v1.h"
#include <pdp10-sixbit.h>

#define CAPACITY 7168U
kword_t das_overlay_window_v1[CAPACITY];
extern const kword_t das_overlay_manifest_v1[];
static struct das_overlay_v1 loader = DAS_OVERLAY_INIT_V1;
static int data;
static kword_t path[] = {
    14UL, PDP10_SIX6('/','C','O','N','F','I'),
    PDP10_SIX6('G','/','D','O','V','L'),
    PDP10_SIX6('0','2',' ',' ',' ',' ')
};

/* Called by the parent overlay. The child replaces its own caller's
 * instructions, so all loader/gate code must be resident. */
int probe_child_v1(unsigned int id, int *p, int *r)
{
    return das_overlay_child_v1(&loader, id, p, r);
}

/* The child must not be able to evict itself or close its backing. */
int probe_leaf_v1(int *p)
{
    int r;
    if (das_overlay_child_v1(&loader, 2U, p, &r) == 0 ||
        das_overlay_call_v1(&loader, 0U, p, &r) == 0 ||
        das_overlay_close_v1(&loader) == 0 ||
        das_overlay_open_v1(&loader, path, das_overlay_manifest_v1,
            das_overlay_window_v1, CAPACITY) == 0)
        return -100;
    *p += 10;
    return *p + 3;
}

int main(void)
{
    int r;
    const char *s = "DAS CHILD OVERLAY V1 PASS\n";
    data = 10;
    if (das_overlay_open_v1(&loader, path, das_overlay_manifest_v1,
            das_overlay_window_v1, CAPACITY) != 0)
        return 1;
    if (das_overlay_child_v1(&loader, 1U, &data, &r) == 0)
        return 2;
    if (das_overlay_call_v1(&loader, 0U, &data, &r) != 0)
        return 3;
    if (r != 32 || data != 29)
        return r < 0 ? -r : 4;
    if (das_overlay_close_v1(&loader) != 0)
        return 5;
    while (*s)
        (void)dsys_writechar(1, *s++);
    return 0;
}
