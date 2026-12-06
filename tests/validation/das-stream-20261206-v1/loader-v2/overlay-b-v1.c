extern int probe_leaf_v1(int *);

int overlay_b_v1(void *p)
{
    return probe_leaf_v1((int *)p);
}
