# V152 structured process lifetime (private candidate)

V151's connected-tree scan cannot recover children already adopted by INIT.
V152 instead establishes ownership before RUN publication. An explicit
SYS_RUN_SCOPED (04 octal) modifier is orthogonal to the existing 0..2 group
modes. CRED bit35, previously unused, records irreversible scoped lifetime;
RUN inherits it and committed EXEC preserves it. A marked process never
publishes its own zombie or releases its stable u-area while any direct
child exists. Each child has the same invariant, therefore a completed
child represents an entirely completed subtree. No per-process new word.

The existing terminal owner path closes FILEs and releases VM first. Before
u-area free, the scoped owner scans direct children, reaps already completed
zombies, and queues mandatory TERM on stable live children using the existing
non-sleeping deferred-event path. Unpublished SIDL rollback, transitional
owners and private FILE-close continuations remain owned; the exiting parent
retains its own slot/u-area and retries through the existing post-VM finalizer
clock. No recursive foreign close, extra scheduler wait class or group kill.
When a child finishes while its scoped parent is not WAITable, retain its
zombie under that parent, even during a swap/terminal transition. The finalizer
will reap it. Unmarked parents keep ordinary INIT adoption.

RUN's final publication check uses the same uncaught fatal mask as the
owner-return gate; reject before FILE ref acquisition and SRUN if INT, TERM,
HUP or PIPE is pending uncaught. Caught and nonfatal events do not reject.
Speculative FD mappings are still borrowed, so existing slot discard is
used, never a close-all on provisional FILE words.

Open design/qualification: DSH must explicitly opt in only its intended
worker stages; a dedicated permission-checked mandatory root-cancellation
operation is still needed for a root with caught TERM (V151's broad scan
is not part of this candidate). Decide whether ordinary normal worker
completion drains local background jobs in userspace or intentionally
cancels them through scoped EXIT. The prototype force-terminates descendants
on any scoped EXIT, including a normal exit. Scope persists across session,
domain and UID changes: this is a lifetime contract, not ordinary PID/PGRP
permission bypass for arbitrary callers; review this rule explicitly before
adoption. Real late RUN interruption, provider/MM refusals, swap transitions,
low-memory and KCC full-kernel qualification remain open. No DSH feature
enabled or production source changed by this experiment.
