/* Exercise a live parent continuation across complete window replacement. */
#include "das_overlay.h"
#include <pdp10-sixbit.h>

#define CAPACITY 7168U
kword_t das_overlay_window[CAPACITY];
extern const kword_t das_overlay_manifest[];
static struct das_overlay loader = DAS_OVERLAY_INIT;
static int data;
static kword_t path[] = {
    12UL, PDP10_SIX6('/','C','O','N','F','I'),
    PDP10_SIX6('G','/','D','O','V','L')
};

/* Called by the parent overlay. The child replaces its own caller's
 * instructions, so all loader/gate code must be resident. */
int probe_child_v1(unsigned int id, int *p, int *r)
{
    return das_overlay_child(&loader, id, p, r);
}

/* The child must not be able to evict itself or close its backing. */
int probe_leaf_v1(int *p)
{
    int r;
    if (das_overlay_child(&loader, 2U, p, &r) == 0 ||
        das_overlay_call(&loader, 0U, p, &r) == 0 ||
        das_overlay_close(&loader) == 0 ||
        das_overlay_open(&loader, path, das_overlay_manifest,
            das_overlay_window, CAPACITY) == 0)
        return -100;
    *p += 10;
    return *p + 3;
}

int main(void)
{
    int r;
    const char *s = "DAS CHILD OVERLAY V1 PASS\n";
    data = 10;
    if (das_overlay_open(&loader, path, das_overlay_manifest,
            das_overlay_window, CAPACITY) != 0)
        return 1;
    if (das_overlay_child(&loader, 1U, &data, &r) == 0)
        return 2;
    if (das_overlay_call(&loader, 0U, &data, &r) != 0)
        return 3;
    if (r != 32 || data != 29)
        return r < 0 ? -r : 4;
    if (das_overlay_close(&loader) != 0)
        return 5;
    while (*s)
        (void)dsys_writechar(1, *s++);
    return 0;
}
