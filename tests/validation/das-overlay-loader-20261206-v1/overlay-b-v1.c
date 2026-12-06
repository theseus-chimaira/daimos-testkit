extern int das_overlay_probe_helper_v1(int x);

/* No writable overlay state. The resident caller owns this value. */
int overlay_b_v1(void *p)
{
    int *v = (int *)p;
    *v += 10;
    return das_overlay_probe_helper_v1(*v);
}
