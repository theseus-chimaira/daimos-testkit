# DAIMOS OS acceptance: consolidated evidence reference V15

The current test registrations, scripts, fixtures and their oracles
are authoritative. This summary consolidates historical OS reports,
not their test code. No new test execution or PASS result is claimed.

Retain the scoped KCORE closures documented in DAIMOS/KCORE.MD and
pdp10-doc/STATUS/KCORE-ACCEPTANCE-V15.MD. The external testkit must
continue to test original owner transitions, negative fault controls,
actual device-model I/O/PI scheduling, terminal and process lifetime,
native record semantics and clean media. A host-only verification or
static registration count does not substitute for guest execution.

Keep the per-test README and any document referenced by test code,
active worklists, manifests or other repositories. Preserve all
probe input files and non-document test data. Removed stand-alone
historical reports remain byte-for-byte recoverable from the local
archive snapshot; their results are not generalized to current builds.

Current full OS regression and per-utility coverage are tracked in
TODO.MD, STATUS.MD and REGRESSION-MATRIX.MD. Source-matched test
execution, not documentation consolidation, establishes acceptance.

Original historical documents: local Git ref `archive/documentation-before-v15-20261209` in the
corresponding repository. Browse that snapshot for exact original
reports, provenance, measurements, commands and negative results.
