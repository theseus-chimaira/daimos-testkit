# DSH V81 exact-image regression

Four changed assembler inputs replace the corresponding V79 testkit
snapshot objects: libc/u, dsh/dsh_env, overlay/parse and overlay/dispatch.
The other sixteen inputs are taken from the adjacent V79 fixture. This
is not the production source. Source experiments and differential tests
are the V80/V81 scripts in the parent directory. The new native decimal
formatter is a real DAIMOS libc archive member (uint-s6-v1.s).

Use the V79 replay environment (matching GCC v260 r4 libgcc ABI, DAS,
DARC, P10FOLD and sibling DAS packer), with the DAIMOS V80 libc change:

    python3 tests/experiments/dsh-v81-replay-20261207/replay-v81.py

The fresh complete links verify both original V81 SHA256 values and
both overlay manifests with and without strip. Initial 11063 words.
No reliance on the original scratch directory; no installed changes.
