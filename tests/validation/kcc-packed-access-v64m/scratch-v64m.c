/* Each function must preserve the GCC ABI's call-preserved AC16. */
typedef unsigned _KCCtype_int32 u32;
char *scratch_cast_v64m(void *p) { return (char *)p; }
u32 scratch_load_v64m(u32 *p) { return *p; }
u32 scratch_store_v64m(u32 *p, u32 x) { return *p=x; }
int scratch_eq_v64m(u32 *p, u32 *q) { return p==q; }
u32 *scratch_add_v64m(u32 *p, int n) { return p+n; }
