" Syntax for Lark parser grammar files (https://lark-parser.readthedocs.io)
" No treesitter grammar is available through nvim-treesitter, so plain vim
" syntax rules it is.
"
" NOTE on ordering: items matching at the same start position are resolved
" by definition order (later wins). Comments are defined after the
" string/regex matches so that "//" is a comment and not an empty regex,
" and larkOperator comes before larkRule so a lone "?" cannot discard a
" whole "^"-anchored rule match on lines like `?start:`.

if exists("b:current_syntax")
  finish
endif

" literals / regexps (single line; lark regexps can contain quotes, so a
" region would run away on lines like STRING: /"[^"]*"/ )
syn match larkString +"\%(\%(\\.\|[^"\\]\)\)*"+
syn match larkString +'\%(\%(\\.\|[^'\\]\)\)*'+

" terminal regexps: /.../
syn match larkRegex +/\%(\%(\\.\|[^/\\]\)\)*/+

" comments
syn region larkBlockComment start="/\*" end="\*/" contains=@Spell fold
syn match larkLineComment "//.*" contains=@Spell

" directives: %import %ignore %declare %override
syn match larkDirective "\(^\|\s\)%\w\+"

" grammar operators
syn match larkOperator "[|()\[\]{}?*+~]"

" rule definitions at the start of a line: name:, ?name:, !name:,
" name.2 (priority), name[arg] (templates)
syn match larkRule "^\s*[!?]\?\h\w*\(\.\d\+\)\?\(\[[^\]]*\]\)\?\s*\ze:"

" alias after ->
syn match larkAlias "->\s*\h\w*"

hi def link larkLineComment   Comment
hi def link larkBlockComment  Comment
hi def link larkDirective     PreProc
hi def link larkString        String
hi def link larkRegex         String
hi def link larkRule          Function
hi def link larkAlias         Type
hi def link larkOperator      Operator

let b:current_syntax = "lark"
