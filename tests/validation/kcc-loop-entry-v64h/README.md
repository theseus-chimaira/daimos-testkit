# Parser loop entry and conditional validation v64h

Set KCC_BASE_SOURCE to 100e365 and KCC_SOURCE to v64h.
Set PDP10_PREFIX to the installed tools. Run run-v64h.py.

The test checks KPTB identity, KIR3-to-KIR4 annotation changes
and backend output in both optimization modes. Eleven focused
loops verify positive and negative entry proofs, signed/unsigned
word arithmetic, volatile access, wide values, overwritten
bindings, calls, aliasing and short-circuit semantics. A zero
divisor is compiled but not executed. Invalid proof placement
and mixed KIR versions must be rejected. Focused and corpus
programs execute on PDP-6.

Run run-return-v64h.sh with KCC_BASE_HOST and KCC_HOST set to
the hosted integrated v64g and corrected compilers. This
reproduces the independent preexisting findconst defect: the old
program exits 1 and the corrected program exits 0. The expected
old failure is specific to the stated baseline.
