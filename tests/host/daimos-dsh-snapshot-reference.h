/* Independent copy-out serializer, adapted from the frozen reference.
 * Hosted length fields are not native counted words: serialize them
 * explicitly, without type punning or dependence on struct padding. */
struct ref_pipe_writer {
        kword_t *block;
        unsigned int base, count, limit;
};

static int
ref_pipe_put(struct ref_pipe_writer *w, kword_t value)
{
        unsigned int h, n, p;
        n = w->count % DSH_PIPE_CHUNK;
        h = w->base + w->count - n + w->count / DSH_PIPE_CHUNK;
        p = h + n + 1U;
        if (p >= w->limit) return -1;
        if (w->block) {
                w->block[h] = (n+1U)*6U;
                w->block[p] = value;
        }
        ++w->count;
        return 0;
}

static int
ref_pipe_words(struct ref_pipe_writer *w,const kword_t *p,unsigned int n)
{
        while(n--) if(ref_pipe_put(w,*p++)) return -1;
        return 0;
}

static int
ref_pipe_record(struct ref_pipe_writer *w,const kword_t *p)
{
        if(p[0]>DSH_S6_MAX_CHARS) return -1;
        return ref_pipe_words(w,p,1U+((unsigned int)p[0]+5U)/6U);
}

static int ref_pipe_send_functions(struct ref_pipe_writer *w);

static int
ref_pipe_snapshot(struct ref_pipe_writer *w,struct dsh_state *st,
    unsigned int argc,kword_t **argv,unsigned int sections,
    const kword_t *body,unsigned int body_words)
{
        struct dsh_s6 name,value;
        struct s6opt_word word;
        unsigned int i,positions;
        int kind;
#if DSH_MINIMAL_PROFILE
        (void)body; (void)body_words;
        if (!argc) return -1;
#endif
        positions=(sections&DSH_SNAP_POS)?st->argc:0U;
        if(argc>DSH_MAX_ARGS || (!argc && (!body || !body_words)) ||
            st->argc>DSH_MAX_ARGS ||
            ref_pipe_put(w,DSH_PIPE_MAGIC) || ref_pipe_put(w,st->status) ||
            ref_pipe_put(w,dsh_pipe_mask&7U) || ref_pipe_put(w,dsh_opt_offset) ||
            ref_pipe_record(w,(const kword_t *)&st->identity) ||
            ref_pipe_put(w,positions)) return -1;
        for(i=0U;i<positions;++i) {
                if(!dsh_opt_word(st->counted_args,st->argc,i,&word) ||
                    ref_pipe_put(w,word.len) ||
                    ref_pipe_words(w,word.words,(word.len+5U)/6U)) return -1;
        }
        /* A zero kind terminates each bounded list. Export and local
         * visibility are captured, but restoration frames are not shared. */
        if(sections&DSH_SNAP_VAR) for(i=0U;i<DSH_MAX_VARS;++i) {
                kind=reference_var_copy(st,i,&name,&value);
                if(kind && (ref_pipe_put(w,(kword_t)kind) ||
                    ref_pipe_put(w,name.len) ||
                    ref_pipe_words(w,name.words,(name.len+5U)/6U) ||
                    ref_pipe_put(w,value.len) ||
                    ref_pipe_words(w,value.words,(value.len+5U)/6U))) return -1;
        }
        if(ref_pipe_put(w,0U)) return -1;
        if(sections&DSH_SNAP_ALIAS) for(i=0U;i<DSH_MAX_ALIASES;++i) {
                if(!st->aliases[i]) continue;
                if(ref_pipe_record(w,st->aliases[i]) ||
                    ref_pipe_record(w,dsh_alias_value(st->aliases[i]))) return -1;
        }
        if(ref_pipe_put(w,0U) ||
            ((sections&DSH_SNAP_FUNC)?ref_pipe_send_functions(w):ref_pipe_put(w,0U)) ||
            ref_pipe_put(w,argc)) return -1;
#if !DSH_MINIMAL_PROFILE
        if(!argc) return ref_pipe_put(w,body_words) ||
            ref_pipe_words(w,body,body_words);
#endif
        for(i=0U;i<argc;++i) if(ref_pipe_record(w,argv[i])) return -1;
        return 0;
}

static int
ref_pipe_send_functions(struct ref_pipe_writer *w)
{
        unsigned int i,n;
        for(i=0U;i<DSH_MAX_FUNCS;++i) {
                const struct dsh_function_store *f=&dsh_functions[i];
                if(!f->name) continue;
                if(ref_pipe_record(w,f->name)) return -1;
                n=PF62_SPAN(f->name[-1]);
                if(ref_pipe_put(w,n) || ref_pipe_words(w,f->name-n,n)) return -1;
        }
        return ref_pipe_put(w,0U);
}

