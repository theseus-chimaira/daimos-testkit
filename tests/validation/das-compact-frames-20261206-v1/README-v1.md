# DAS compact state and startup qualification

V13 and V14 use the corrected private KCC from the V12 expression
qualification. Repeat the existing expression, mixed-expression,
installed regression and stress runners with the exact native pair.
Set DAIMOS_REPO, DAS_ROOT, EXPECTED_NATIVE, PDP10_KCC, WORK,
FIXTURES, BUNDLE_NAME=DOVL02, DAS_GUEST_OUTPUT_DIR=/WORK.
For startup-build-v1.sh, set REFERENCE_FIXTURES to the independent
FORWARD.S/DOBJ fixtures and FIXTURES to a fresh directory; use the
same DAIMOS checkout and compiler as the target build. Then run
startup-run-v1.sh with that directory and the exact native pair.

Five legal DAS command lines differ only by 0, 4, 8, 12 or 16
unrelated counted SIXBIT environment records of length 102.
Each child has an isolated scratch directory. All results are
compared with the same independent FORWARD oracle. The private
stack-observer-v3.py additionally prints the logical PC at the
last observed high-water instruction, without changing guest
memory. Use matching kernel/DAS maps and bundle identity.
The fixed legacy 1024-word stack/startup reservation remains
unchanged. No universal stack bound follows from these probes.
