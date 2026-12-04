/* Test input only: verify independently emitted function text sections. */
int overlay_probe_helper_v1(int x)
{
        return x * 3;
}

int overlay_probe_caller_v1(int x)
{
        return overlay_probe_helper_v1(x) + 1;
}
