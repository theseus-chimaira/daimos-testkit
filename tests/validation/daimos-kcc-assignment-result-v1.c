/* An assignment value may be converted or modified without changing its
 * register-resident lvalue. Exercise word pointers and word integers. */
#include <stddef.h>
struct item { int value; struct item *next; };
static struct item nodes[3];
int __test_exit;
static void *volatile saved;
static int volatile source = 01000001;
struct item *advance(struct item *p)
{
    return p->next;
}
void *opaque(void)
{
    return saved;
}
int probe_null(register struct item *p)
{
    if ((p = advance(p)) == NULL || (p = advance(p)) == NULL)
        return 0;
    return p->value;
}
int probe_void(register struct item *p)
{
    if ((void *)(p = advance(p)) == opaque())
        return 0;
    return p->value;
}
unsigned long probe_raw(register struct item *p)
{
    if ((p = advance(p)) != NULL)
        return (unsigned long)p;
    return 0;
}
unsigned long probe_void_raw(register struct item *p)
{
    if ((void *)(p = advance(p)) != opaque())
        return (unsigned long)p;
    return 0;
}
int probe_int(register int n)
{
    if ((n = source) + 1 == 01000002)
        return n;
    return 0;
}
int probe_cast(register int n)
{
    if ((unsigned short)(n = source) == 1)
        return n;
    return 0;
}
int main(void)
{
    nodes[0].next = &nodes[1];
    nodes[1].next = &nodes[2];
    nodes[2].next = NULL;
    nodes[1].value = 17;
    nodes[2].value = 29;
    saved = &nodes[2];
    if (probe_null(&nodes[0]) != 29) return 1;
    if (probe_null(&nodes[1]) != 0) return 2;
    if (probe_void(&nodes[0]) != 17) return 3;
    if (probe_void(&nodes[1]) != 0) return 4;
    if (probe_raw(&nodes[0]) != (unsigned long)&nodes[1]) return 7;
    if (probe_void_raw(&nodes[0]) != (unsigned long)&nodes[1]) return 8;
    if (probe_int(0) != source) return 5;
    if (probe_cast(0) != source) return 6;
    return 0;
}
