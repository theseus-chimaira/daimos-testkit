extern int das_overlay_probe_helper_v1(int x);

int overlay_a_v1(void *p)
{
    int *v = (int *)p;
    ++*v;
    return das_overlay_probe_helper_v1(*v);
}
