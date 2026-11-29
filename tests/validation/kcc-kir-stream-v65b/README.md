# Streaming KIR7 string records (v65b)

Set KCC_BASE_SOURCE to f2b7c10, KCC_SOURCE to the candidate,
and PDP10_PREFIX to installed tools. Run run-v65b.py.
Both split generators use the compact v65a symbol/type profile.
Compare KPT, KIR, KPCODE and assembly byte for byte. Test multiple
full-size 510-octet string payloads, ninth-bit and wide characters,
and truncated/oversized/malformed string and fixed records. Reject
invalid input with normal exit status 1. No wire version change.
