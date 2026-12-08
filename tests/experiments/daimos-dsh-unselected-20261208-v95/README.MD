# Unselected V95 C trials

Reader patch: private packed text object 179->171 TEXT. Old/new actual
V90 reader fixture passes with GCC and KCC on SIMH/AAP. Identical AAP
fixture GCC147106->151614 (+3.06%), KCC191129->199934 (+4.61%). Not
selected because the common normal/overflow loop adds hotpath tests.
Retain current reader and exact no-read-ahead semantics. Use existing
V90 shared-reader native fixture and compile old/patched source with
U_LIBC_PACKED_ONLY. No changes applied to production libc.

Search patch: private V94 executor4972->4951 TEXT, three raw searches
reuse existing libc u_s6_find. Extracting its 22-word archive member
would offset the local reduction before folding. Not linked or tested.
A separate direct-dirent trial reached4947 TEXT, but canonical unused
SIXBIT payload padding was not proven equivalent; not selected.

All experiments are size trials, not production changes or candidates
for automatic application. See USER/DSH-PARSER-LIST-COMPACTION-20261208-V95.MD.
