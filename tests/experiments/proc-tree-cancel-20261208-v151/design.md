# V151 scoped child cancellation experiment

The existing PID/PGRP TERM path can remotely close FILEs and adopt children;
walking the parent tree through that path cannot preserve ancestry. A new
explicit direct-child operation should first validate and then queue mandatory
TERM on the connected subtree, without calling remote close/finalization.

The prototype uses two non-sleeping scans of the compact three-word table.
Membership is obtained by following bounded parent-slot chains, not a group
ID. No extra permanent fields or allocation. All live connected members must
have stable u-areas, and satisfy the ordinary UID/root and domain rule before
any marking. Reject the entire request on failure. Already finalizing or
unpublished members are not safe to inspect; rejection is intentional.
The commit pass uses the existing deferred-fatal event path. It must not
release FILEs or change parent links. Ordinary PID/PGRP remains unchanged.

This is only the first component of a lifetime contract. A connected-tree
snapshot does not include previously adopted descendants, and a suspended
RUN can publish a child after the scan. Until those races are solved with a
native ownership invariant, do not replace the DSH direct-child cancel loop
or enable nested background jobs. Do not equate TERM queued with resources
reaped. A completed design must preserve default INIT adoption for unrelated
processes and respect existing transition/provider/VM ownership.
