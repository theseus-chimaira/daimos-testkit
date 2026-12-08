# Alias and raw range size probes V83

Unselected source-only alternatives against exact V79 executor. The
pair-record variants use exact-length counted name/value blocks;
packed=5274, bounded=5265, replace=5253 TEXT vs 5214 control. The
single-record variant=5241 TEXT, excluding its unimplemented shared
prefix comparison and range output entries. No linked or behavioral
qualification of these variants, no production representation change.
The direct-operand ranges variant=5166 TEXT, but needs 63 TEXT of
additional slice/find archive members before folding; selected direct
variant with bounded loops=5167 needs neither new archive member.
