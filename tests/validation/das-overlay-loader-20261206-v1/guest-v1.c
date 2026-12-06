/* Target ABI and actual replacement test. The one window is in resident
 * BSS; overlay entry functions are separately linked at its address. */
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
    PDP10_SIX6('0','1',' ',' ',' ',' ')
};

/* A call from overlay to resident code must keep the existing return
 * address valid. A recursive overlay invocation must be rejected. */
int das_overlay_probe_helper_v1(int x)
{
    int ignored;
    if (das_overlay_call_v1(&loader, 1U, &data, &ignored) == 0)
        return -100;
    if (das_overlay_close_v1(&loader) == 0 ||
        das_overlay_open_v1(&loader, path, das_overlay_manifest_v1,
            das_overlay_window_v1, CAPACITY) == 0)
        return -100;
    return x + 3;
}

static void say(const char *s)
{
    while (*s)
        (void)dsys_writechar(1, *s++);
    (void)dsys_writechar(1, '\n');
}

int main(void)
{
    int r;
    data = 10;
    if (das_overlay_open_v1(&loader, path, das_overlay_manifest_v1,
            das_overlay_window_v1, CAPACITY) != 0)
        return 1;
    if (das_overlay_call_v1(&loader, 0U, &data, &r) != 0 ||
            r != 14 || data != 11)
        return 2;
    if (das_overlay_call_v1(&loader, 0U, &data, &r) != 0 ||
            r != 15 || data != 12)
        return 3;
    if (das_overlay_call_v1(&loader, 1U, &data, &r) != 0 ||
            r != 25 || data != 22)
        return 4;
    if (das_overlay_call_v1(&loader, 3U, &data, &r) == 0)
        return 5;
    if (das_overlay_call_v1(&loader, 2U, &data, &r) != 0 ||
            r != 27 || data != 27)
        return 8;
    if (das_overlay_call_v1(&loader, 0U, &data, &r) != 0 ||
            r != 31 || data != 28)
        return 6;
    if (das_overlay_close_v1(&loader) != 0)
        return 7;
    say("DAS OVERLAY V1 PASS");
    return 0;
}
