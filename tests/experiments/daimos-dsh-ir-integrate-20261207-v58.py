#!/usr/bin/env python3
"""Private single-representation shell experiment.
Keep source emission for background workers, replace AST consumers.
Generate sources without changing the production DAIMOS tree.
"""
from pathlib import Path
import re, subprocess, sys
repo, out = map(Path, sys.argv[1:])
src = repo / 'userland/dsh'
here = Path(__file__).resolve().parent
subprocess.run([sys.executable, str(here/'daimos-dsh-ir-parser-build-20261207-v57.py'),
                str(repo), str(out/'parser-v57.c')], check=True)
s = (src/'dsh_exec.c').read_text()
s = s.replace('#include "dsh_parse.h"', '#include "daimos-dsh-ir-parser-20261207-v57.h"')
a = s.index('struct dsh_function_store')
s = s[:a] + '''/* Trusted parser-emitted relative records. All children refer to
 * header offsets within the current body. No argument index arrays. */
static unsigned int
ir58_child(const kword_t *base, const kword_t *node, unsigned int slot)
{
        unsigned int shift, delta;
        shift = (IR57_TYPE(*node) == DSH_N_IF ? 5U : 10U) + 10U*slot;
        delta = (unsigned int)((*node >> shift) & 01777UL);
        return delta ? ((unsigned int)(node-base)+delta)&01777U : DSH_NONE;
}

static const kword_t *
ir58_arg(const kword_t *node, unsigned int i)
{
        ++node;
        while(i--)
                node += dsh_record_words(node);
        return node;
}

''' + s[a:]
s = s.replace('struct dsh_node *nodes;', 'kword_t *nodes;')
s = s.replace('const struct dsh_node *', 'const kword_t *')
a = s.index('/* A function owns one allocation:')
b = s.index('static int\ndsh_define_function(',a)
s = s[:a] + '''/* The grammar emits each subtree as one contiguous slice.
 * Count its nodes and find its extent; no record cloning/rebasing.
 * Only trusted parser output and its exact block copies enter here. */
static void
ir58_extent(const kword_t *nodes, unsigned int pc,
    unsigned int *low, unsigned int *high, unsigned int *used)
{
        const kword_t *n = nodes + pc;
        unsigned int type = IR57_TYPE(*n), argc, i, child, end;
        ++*used;
        if (pc < *low)
                *low = pc;
        argc = type == DSH_N_IF ? 0U : IR57_ARGC(*n);
        if (type == DSH_N_SIMPLE) {
                argc += (IR57_FLAGS(*n) & DSH_REDIR_IN) != 0U;
                argc += (IR57_FLAGS(*n) & DSH_REDIR_OUT) != 0U;
        }
        end = (unsigned int)(ir58_arg(n,argc)-nodes);
        if (end > *high)
                *high = end;
        if (type == DSH_N_SIMPLE)
                return;
        for (i=0U; i<(type==DSH_N_IF?3U:2U); ++i) {
                child=ir58_child(nodes,n,i);
                if (child!=DSH_NONE)
                        ir58_extent(nodes,child,low,high,used);
        }
}

''' + s[b:]
a=s.index('static int\ndsh_define_function('); b=s.index('static int\ndsh_exec_function(',a)
t=s[a:b].replace('struct dsh_node *body;', 'kword_t *body;')
t=t.replace('unsigned int needed, args, used, copied, name_words;', 'unsigned int needed, low, high, root, words, name_words;')
t=t.replace('        int rc;\n','')
t=t.replace('        needed = args = 0U;\n        if (dsh_walk_function_node(0, 0, &needed, &args, nodes,\n            n->child[DSH_CHILD_LEFT], 0) != DSH_OK ||\n            dsh_function_nodes_used - old_count + needed >\n            DSH_FUNC_MAX_NODES)', '''        root = ir58_child(nodes,n,0U);
        low = 01777U;
        high = needed = 0U;
        ir58_extent(nodes,root,&low,&high,&needed);
        if (dsh_function_nodes_used - old_count + needed >
            DSH_FUNC_MAX_NODES)''')
x=t.index('        body = dsh_ast_alloc('); y=t.index('        if (dsh_s6_pack(',x)
t=t[:x]+'''        words = high-low+1U;
        body = dsh_heap_alloc(words+name_words);
        if (body == 0)
                return DSH_ERROR;
        /* Word zero holds the stored function's root, not its length.
         * Relative offsets remain correct in the relocated slice. */
        body[0] = root-low+1U;
        for (i=1U; i<words; ++i)
                body[i] = nodes[low+i-1U];
        saved_name = body+words;
'''+t[y:]
t=t.replace('.used_nodes = used;', '.used_nodes = needed;').replace('old_count + used;', 'old_count + needed;')
s=s[:a]+t+s[b:]
s=s.replace('dsh_exec_node(st, fn->nodes, 0U)', 'dsh_exec_node(st, fn->nodes, (unsigned int)fn->nodes[0])')
# Expansion consumes one inline record at a time; pass redirect cursor
# to the existing expanded-command path (no duplicate argument scan).
a=s.index('static int\ndsh_expand_node_argv(');b=s.index('static int\ndsh_exec_assignment(',a)
t=s[a:b].replace('struct dsh_argv *v)', 'struct dsh_argv *v, const kword_t **paths)')
t=t.replace('        unsigned int i;', '        unsigned int i, argc = IR57_ARGC(*n), flags = IR57_FLAGS(*n);\n        const kword_t *p = n+1U;')
t=t.replace('n->argc','argc').replace('n->child[DSH_NODE_FLAGS]','flags').replace('n->args[i]','p')
t=t.replace('                if (dsh_argv_insert', '                p += dsh_record_words(p);\n                if (dsh_argv_insert')
t=t.replace('        if (dsh_alias_expand', '        *paths = p;\n        if (dsh_alias_expand')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_open_node_fds(');b=s.index('static void\ndsh_close_node_fds(',a)
t=s[a:b].replace('const kword_t *n, int basein', 'unsigned int flags, const kword_t *paths, int basein')
t=t.replace('n->child[DSH_NODE_FLAGS]','flags').replace('n->redir[DSH_PATH_IN]','paths').replace('n->redir[DSH_PATH_OUT]','paths')
t=t.replace('                if (infd < 0)\n                        return -1;', '                if (infd < 0)\n                        return -1;\n                paths += dsh_record_words(paths);')
s=s[:a]+t+s[b:]
a=s.index('static void\ndsh_close_node_fds(');b=s.index('/* Both worker modes',a)
t=s[a:b].replace('const kword_t *n,','unsigned int flags,').replace('n->child[DSH_NODE_FLAGS]','flags')
s=s[:a]+t+s[b:]
a=s.index('static int\ndsh_exec_simple_expanded(');b=s.index('static unsigned int\ndsh_job_status(',a)
t=s[a:b].replace('const kword_t *n,\n    unsigned int argc', 'unsigned int flags,\n    const kword_t *paths, unsigned int argc',1)
t=t.replace('dsh_open_node_fds(n,', 'dsh_open_node_fds(flags, paths,').replace('dsh_close_node_fds(n,','dsh_close_node_fds(flags,')
t=t.replace('        struct dsh_argv v;','        struct dsh_argv v;\n        const kword_t *paths;').replace('dsh_expand_node_argv(st, n, &v)', 'dsh_expand_node_argv(st, n, &v, &paths)').replace('dsh_exec_simple_expanded(st, n, v.argc, v.index,', 'dsh_exec_simple_expanded(st, IR57_FLAGS(*n), paths, v.argc, v.index,')
s=s[:a]+t+s[b:]
# Existing source serializer remains for this checkpoint; scan records
# directly, including the final redirect records.
a=s.index('static int\ndsh_emit_simple(');b=s.index('static int\ndsh_emit_case(',a)
t=s[a:b].replace('        unsigned int i, j;', '        unsigned int i, j, argc = IR57_ARGC(*n), flags = IR57_FLAGS(*n);\n        const kword_t *p = n+1U;')
t=t.replace('n->argc','argc').replace('n->child[DSH_NODE_FLAGS]','flags').replace('n->args[i]','p')
t=t.replace('                        return -1;\n        }\n        if ((flags & DSH_REDIR_IN)', '                        return -1;\n                p += dsh_record_words(p);\n        }\n        if ((flags & DSH_REDIR_IN)',1)
t=t.replace('n->redir[DSH_PATH_IN]','p').replace('n->redir[DSH_PATH_OUT]','p')
t=t.replace('dsh_emit_record_path(out, p) != 0)\n                        return -1;\n        }', 'dsh_emit_record_path(out, p) != 0)\n                        return -1;\n                p += dsh_record_words(p);\n        }',1)
s=s[:a]+t+s[b:]
# Remaining consumers have exactly the original control-flow decisions.
# Inline record iterator in FOR/CASE; indexed lookup only for emitter.
a=s.index('static int\ndsh_exec_for(');b=s.index('/* Tail transitions',a)
t=s[a:b].replace('        unsigned int i;','        unsigned int i;\n        const kword_t *p;',1)
t=t.replace('        status = 0;\n        for (i = 1U;', '        p = ir58_arg(n,1U);\n        status = 0;\n        for (i = 1U;',1)
t=t.replace('n->args[i]','p').replace('                status = dsh_exec_node', '                p += dsh_record_words(p);\n                status = dsh_exec_node',1)
t=t.replace('                const kword_t *a;', '                const kword_t *a, *p;')
t=t.replace('                for (i = 0U; i < a->argc;', '                p = a+1U;\n                for (i = 0U; i < a->argc;')
t=t.replace('a->args[i]','p').replace('                                return (int)a->child[DSH_CHILD_LEFT];', '                                return (int)a->child[DSH_CHILD_LEFT];\n                        p += dsh_record_words(p);')
s=s[:a]+t+s[b:]
a=s.index('/* Compact live payload in address order.')
b=s.index('\nint\ndsh_script_feed(',a)
s=s[:a]+'''/* Direct parser output owns its records. Release the lexer arena
 * before executing, and trim the output reservation to exact size. */
static int
dsh_script_execute(struct dsh_state *st, struct dsh_script *script,
    int *status)
{
        struct dsh_script *saved_workspace;
        kword_t *body;
        unsigned int base, root, used, capacity, words, reserve;
        int rc;

        if (script->ntokens == 0U) {
                dsh_script_init(script);
                *status = 0;
                return DSH_OK;
        }
        base = dsh_nodes_active;
        if (base >= DSH_PARSE_MAX_NODES)
                return DSH_E_OVERFLOW;
        capacity = script->ntokens*2U;
        if (capacity > DSH_PARSE_MAX_NODES-base)
                capacity = DSH_PARSE_MAX_NODES-base;
        reserve = script->words+capacity+1U;
        body = dsh_heap_alloc(reserve);
        if (!body)
                return DSH_E_OVERFLOW;
        rc = ir57_parse(script->tokens,script->ntokens,body,reserve,
            capacity,&root,&used,0,&words,0);
        dsh_script_init(script);
        if (rc == DSH_OK) {
                dsh_heap_trim(body,words);
                dsh_nodes_active = base+used;
                saved_workspace = dsh_script_workspace;
                dsh_script_workspace = script;
                *status = dsh_exec_node(st,body,root);
                dsh_script_workspace = saved_workspace;
                dsh_nodes_active = base;
                st->status = (unsigned int)*status;
        }
        dsh_heap_free(body);
        return rc;
}
''' + s[b:]
# Mechanical remaining field accesses, including IF, CASE, emitter,
# pipeline and background groups. Do not retain AST wrappers.
s=re.sub(r'\b(n|a|arm|group)->child\[DSH_CHILD_(LEFT|RIGHT|EXTRA)\]',lambda m: 'ir58_child(nodes,%s,%sU)'%(m[1],{'LEFT':0,'RIGHT':1,'EXTRA':2}[m[2]]),s)
s=re.sub(r'\b(n|a|arm|group)->argc\b',r'IR57_ARGC(*\1)',s)
s=re.sub(r'\b(n|a|arm|group)->type\b',r'IR57_TYPE(*\1)',s)
s=re.sub(r'\b(n|a|arm|group)->args\[(\w+)\]',r'ir58_arg(\1,\2)',s)
s=s.replace('nodes[stages[i]].args[0]','nodes+stages[i]+1U')
s=s.replace('nodes[ir58_child(nodes,n,0U)].type','IR57_TYPE(nodes[ir58_child(nodes,n,0U)])')
assert 'struct dsh_node' not in s and 'dsh_ast_alloc' not in s and '->child[' not in s
(out/'dsh_exec-v58.c').write_text(s)
# Preserve overlay request layout for LEX, replace only parse arm.
h=(src/'dsh_overlay_v8.h').read_text()
h=h.replace('#include "dsh_parse.h"','#include "daimos-dsh-ir-parser-20261207-v57.h"')
h=h.replace('struct dsh_node *nodes;', 'kword_t *body;\n                        unsigned int words;')
h=h.replace('dsh_record *args;', 'unsigned int *size;')
(out/'dsh_overlay_v8.h').write_text(h)
p=(src/'dsh_overlay_stage_v8.c').read_text()
p=p.replace('#define dsh_parse_tokens dsh_ovl_parse_tokens_v8','#define ir57_parse dsh_ovl_ir57_parse_v58')
p=p.replace('#include "dsh_parse.c"','''/* Shared diagnostic clear is part of the old parser's public API.
 * Retain only that small helper, not the old grammar. */
void dsh_parse_diag_clear(struct dsh_parse_diag *d)
{
        if(d) {
                d->code=DSH_OK; d->token=0U; d->expect=DSH_PE_NONE;
        }
}
#include "parser-v57.c"''')
p=p.replace('return dsh_parse_tokens(r->request.parse.tokens,\n                    r->request.parse.count, r->request.parse.nodes,\n                    r->request.parse.capacity, r->request.parse.args,\n                    r->request.parse.root, r->request.parse.used,\n                    r->request.parse.arg_used);','return ir57_parse(r->request.parse.tokens,\n                    r->request.parse.count,r->request.parse.body,\n                    r->request.parse.words,r->request.parse.capacity,\n                    r->request.parse.root,r->request.parse.used,\n                    r->request.parse.arg_used,r->request.parse.size,0);')
(out/'dsh_overlay_stage-v58.c').write_text(p)
p=(src/'dsh_overlay_v8.c').read_text()
a=p.index('int\ndsh_parse_tokens(')
p=p[:a]+'''int
ir57_parse(const dsh_record *tokens, unsigned int ntokens,
    kword_t *body, unsigned int words, unsigned int max_nodes,
    unsigned int *root, unsigned int *used, unsigned int *arg_used,
    unsigned int *size, struct dsh_parse_diag *diag)
{
        struct dsh_overlay_parse r;
        (void)diag;
        r.operation = DSH_OVERLAY_PARSE;
        r.request.parse.tokens = tokens;
        r.request.parse.count = ntokens;
        r.request.parse.body = body;
        r.request.parse.words = words;
        r.request.parse.capacity = max_nodes;
        r.request.parse.size = size;
        r.request.parse.root = root;
        r.request.parse.used = used;
        r.request.parse.arg_used = arg_used;
        return (*parser_entry)(&r);
}
'''
(out/'dsh_overlay-v58.c').write_text(p)
