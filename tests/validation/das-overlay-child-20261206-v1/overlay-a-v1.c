extern int probe_child_v1(unsigned int, int *, int *);

int overlay_a_v1(void *p)
{
    int *v = (int *)p;
    int r = -77;
    int local = 1234;
    ++*v;
    if (probe_child_v1(0U, v, &r) == 0 || r != -77 ||
        probe_child_v1(3U, v, &r) == 0 || r != -77)
        return -6;
    if (probe_child_v1(1U, v, &r) != 0)
        return r == -77 ? -7 : -8;
    if (r != 24 || *v != 21 || local != 1234)
        return -9;
    /* Child C overwrites the entire window, not just the first words. */
    if (probe_child_v1(2U, v, &r) != 0)
        return r == 24 ? -10 : -11;
    if (r != 26 || *v != 26)
        return -12;
    *v += 3;
    return *v + 3;
}
