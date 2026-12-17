" nvim defaults already cover: nocompatible ai ls=2 hls is wmnu bs ar hidden ttimeoutlen
filetype plugin indent on | syntax on                                                           " explicit: nvim's defaults run after init, and its syntax load would clear our FileType syn rules
set shell=/bin/bash rnu nu scs nowrap et ve=block noswf nobk nowb sw=2 sts=2 ts=2 path+=** udf udir=~/.nvim/undodir
set grepprg=rg\ --vimgrep grepformat^=%f:%l:%c:%m complete= shada='50,<5000,s100 tags=./tags,tags,.tags,local/tags  " big shada so registers survive between instances
let g:netrw_banner = 0 | let mapleader = "\<Space>"
ino jk <Esc>| nn K <Nop>| nn U <Nop>| nn Q <Nop>
for c in ['Qa qa','QA qa','Q q','W w','WQ wq','Wq wq','E Explore'] | exe 'com! -bar' c | endfor | unl c  " typos; E beats ambiguity (eg. Emmet)
xn < <gv| xn > >gv|                                                                             " visual mode indenting
xn <leader>s "vy:%s/<C-R>v//g<Left><Left>|                                                      " search visual
xn <leader>S "vy:%s//<C-R>v/g<C-b><Right><Right><Right>|
nn <leader>s :%sno/<C-R><C-W>//g<Left><Left>|                                                   " search word
nn <leader>S :%sno//<C-R><C-W>/g<C-b><Right><Right><Right><Right><Right>|
nn <leader>z <Cmd>noh<CR>|                                                                      " clear search highlight
nn <leader>0 <Cmd>set scroll=0<CR>|                                                             " scroll reset
xn <C-y> "*y| xn <C-p> "*p|                                                                     " clipboard yank/paste
nn <C-j> <Cmd>m .+1<CR>==| nn <C-k> <Cmd>m .-2<CR>==|                                           " shuffle line up/down
ino <C-j> <Esc><Cmd>m .+1<CR>==gi| ino <C-k> <Esc><Cmd>m .-2<CR>==gi|
xn <C-j> :m '>+1<CR>gv=gv| xn <C-k> :m '<-2<CR>gv=gv|
nn <C-w>v <Cmd>echo "disabled"<CR>| nn <C-w>s <Cmd>echo "disabled"<CR>
no <leader>; :call nerdcommenter#Comment(1, 'toggle')<CR>|                                      " NERD commenter installed in setup. ':' not <Cmd>: needs visual/count range
let g:NERDCustomDelimiters = #{markdown: #{left: '#', right: ''}}|                              " md: '# ' comments (eg. bqn fences) instead of <!-- -->
let g:markdown_fenced_languages = ['js=javascript']|                                            " md: highlight ```js fences as javascript
cno <C-a> <Home>| cno <C-e> <End>
let g:fzf_vim = #{preview_window: ['right,50%,<50(hidden)', 'ctrl-/']}
com! -bang -nargs=* Rg call fzf#vim#grep('rg --column --line-number --no-heading --color=always --smart-case -- '.shellescape(<q-args>), 1, fzf#vim#with_preview(#{options: '--delimiter : --nth 4..'}), <bang>0)
com! -bang Dirs call fzf#run(fzf#wrap(#{source: 'fd -t d --hidden --no-ignore --exclude .git', sink: 'e', options: '--preview "ls -la {}"'}, <bang>0))
nn <leader>d <Cmd>Dirs<CR>|                                                                     " fzf directories
nn <leader><leader> <Cmd>Files<CR>| nn <leader>/ <Cmd>Rg<CR>| nn <leader>. <Cmd>BLines<CR>| nn <leader>m <Cmd>History<CR>
nn <leader>_ <Cmd>e _.bqn<CR>|                                                                    " open scratch _.bqn in cwd

" per git project session state, shared between vim instances
fu! GitRoot()
  let r = trim(system('git rev-parse --show-toplevel 2>/dev/null')) | return v:shell_error ? '' : r
endf
fu! GitPath()
  let r = GitRoot() | return '/tmp/'.(r == '' ? 'global' : sha256(r))
endf
fu! SearchHist()                                               " global search history: other instances' entries, then ours (newest last)
  let h = filter(map(range(1, histnr('search')), {_, i -> histget('search', i)}), 'v:val != ""')
  let o = filereadable('/tmp/vimsearchhist.txt') ? readfile('/tmp/vimsearchhist.txt') : []
  let l = filter(o, 'index(h, v:val) < 0') + h | return l[max([0, len(l) - 500]):]
endf
fu! OnBlur()
  let f = GitPath() | exe 'wshada! '.f.'.shada'
  if @" != '' | call writefile([@"], '/tmp/vimcopy.txt') | endif
  if @/ != '' | call writefile([@/], '/tmp/vimsearch.txt') | endif
  call writefile(SearchHist(), '/tmp/vimsearchhist.txt')
  call writefile([expand('%:p').':'.line('.')], f.'.file')
endf
" called externally on 'e'. Restore cursor at last position and file in git project
fu! Restore()
  let f = GitPath().'.file'
  if filereadable(f)
    let b = split(get(readfile(f), 0, ''), ':')
    if len(b) > 1 | exe 'e '.fnameescape(b[0]) | call cursor(b[1], 0) | endif
  endif
  call RestoreFocus()
endf
fu! RestoreFocus()
  sleep 20m                                                    " avoid races between instances
  sil! exe 'rshada! '.GitPath().'.shada'
  for [r, f] in [['"', '/tmp/vimcopy.txt'], ['/', '/tmp/vimsearch.txt']]
    if filereadable(f) | call setreg(r, join(readfile(f), "\n")) | endif
  endfor
  if filereadable('/tmp/vimsearchhist.txt') | for s in readfile('/tmp/vimsearchhist.txt') | call histadd('search', s) | endfor | endif
  call histadd('search', @/) | let v:hlsearch = 1
endf

" BQN keymap: \ prefix for glyphs, \\ prefix for extras, \\\ for a literal \
let a ='`1234567890-= ~!@#$%^&*()_+ qwertyuiop[]  QWERTYUIOP{} asdfghjkl;''\ ASDFGHJKL:"| zxcvbnm,./    ZXCVBNM<>?   '
let b ='˜˘¨⁼⌜´˝7∞¯•÷× ¬⎉⚇⍟◶⊘⎊⍎⍕⟨⟩√⋆ ⌽𝕨∊↑∧◁⊔⊏⊐π←→  ↙𝕎⍷𝕣⍋◀U⊑⊒⍳⊣⊢ ⍉𝕤↕𝕗𝕘⊸∘○⟜⋄↩\  ↖𝕊D𝔽𝔾«↺⌾»·˙| ⥊𝕩↓∨⌊□≡∾≍≠    ⋈𝕏C⍒⌈■≢≤≥⇐   '
let c ='AdDESsTtoONnkyRrQqZij01234)!@#*-_|'
let d ="∀ΔΔ∃□□ᐪ◁○⬤ⁿₙ✓☺ℝ↺▫▯Σᵢⱼ₀₁₂₃₄⁰¹²³꘎ⁿₙ|" | " g used for •SHOW
let[a,b]=map([a,b],{i,x->split(x,'\zs *')}) | let a+=['<space>']|let b+=['‿']
for l in ['i','c']|for i in range(len(a))|if a[i]!='\'|exe escape(l.'no'.'\'.a[i].' '.b[i],'|')|endif|endfor|endfor
for l in ['i','c']|for i in range(len(c))|exe escape(l.'no'.'<Bslash><Bslash>'.c[i].' '.matchstr(d,'.',0,i+1),'|')|endfor|endfor
unl a b c d l i
ino <Bslash><Bslash><Bslash> <Bslash>| cno <Bslash><Bslash><Bslash> <Bslash>
nn <Bslash><Bslash>r <Cmd>source $MYVIMRC<CR>
nn <Bslash><Bslash>D mm:%s/•\(SHOW\<Bar>EXIT@\) //g<CR>:noh<CR>`m
nn <Bslash><Bslash>d :s/•\(SHOW\<Bar>EXIT@\) //g<CR>:noh<CR>
xn <Bslash><Bslash>d :s/\%V•\(SHOW\<Bar>EXIT@\) //gi<CR><Esc>
ino <Bslash><Bslash>e •EXIT@<Space>| ino <Bslash><Bslash>E •EXIT@<Space>
nn <Bslash><Bslash>e i•EXIT@ <Esc>| nn <Bslash><Bslash>E I•EXIT@ <Esc>| xn <Bslash><Bslash>e I•EXIT@ <Esc>
ino <Bslash><Bslash>s •SHOW<Space>| ino <Bslash><Bslash>S •SHOW<Space>
nn <Bslash><Bslash>s i•SHOW <Esc>| nn <Bslash><Bslash>S I•SHOW <Esc>| xn <Bslash><Bslash>s I•SHOW <Esc>
fu! FmtBQN()
  call setline(1, split(system('bqf', join(getline(1, '$'), "\n")), "\n", 1))
endf
fu! ExpBQN(l)
  echo system('bqe '.shellescape(a:l))
endf
" BQN syntax, shared by .bqn files and ```bqn fences (c=' contained'). later rules win ties, so Mod2N after Mod1N.
" primitives get bright role colours; user names (Fn, _m, _m_) plain white
fu! BqnSyn(c)
  let r = [['bqnFnN',   '\<[A-Z]\w*']
       \, ['bqnMod1N', '\<_\w*']
       \, ['bqnMod2N', '\<_\w*_\>']
       \, ['bqnFn',    '[-+×÷⋆√⌊⌈|¬∧∨<>≠=≤≥≡≢⊣⊢⥊∾≍⋈↑↓↕«»⌽⍉/⍋⍒⊏⊑⊐⊒∊⍷⊔!𝕎𝕏𝔽𝔾𝕊]']
       \, ['bqnMod1',  '[˙˜˘¨⌜⁼´˝`]']
       \, ['bqnMod2',  '[∘○⊸⟜⌾⊘◶⎉⚇⍟⎊]']
       \, ['bqnSub',  '[𝕨𝕩𝕗𝕘𝕤𝕣]\|•\w*']
       \, ['bqnNum',  '\w\@<!¯\?\(\d\+\(\.\d\+\)\?\(e¯\?\d\+\)\?\|π\|∞\)']
       \, ['bqnStr',  '"\([^"]\|""\)*"\|''.''\|@']
       \, ['bqnAsgn', '[←⇐↩]']
       \, ['bqnPunc', '[⟨⟩\[\]‿·{}()⋄,;:?]']
       \, ['bqnCom',  '#.*$']]
  for [g, p] in r | exe 'syn match' g '%'.p.'%' a:c | endfor
  exe 'syn cluster bqnAll contains='.join(map(r, 'v:val[0]'), ',')
endf
hi bqnFn   ctermfg=114 guifg=#87d787 cterm=NONE gui=NONE
hi bqnMod1 ctermfg=176 guifg=#d787d7 cterm=NONE gui=NONE
hi bqnMod2 ctermfg=222 guifg=#ffd787 cterm=NONE gui=NONE
hi bqnFnN ctermfg=255 guifg=#eeeeee cterm=NONE gui=NONE
hi bqnMod1N ctermfg=255 guifg=#eeeeee cterm=NONE gui=NONE
hi bqnMod2N ctermfg=255 guifg=#eeeeee cterm=NONE gui=NONE
hi bqnSub  ctermfg=110 guifg=#87afd7
hi bqnNum  ctermfg=216 guifg=#ffaf87
hi bqnStr  ctermfg=152 guifg=#afd7d7
hi bqnAsgn ctermfg=255 guifg=#eeeeee cterm=bold gui=bold
hi bqnPunc ctermfg=244 guifg=#808080
hi link bqnCom Comment
hi Todo ctermfg=226 ctermbg=NONE guifg=#ffff00 guibg=NONE cterm=bold gui=bold|                   " TODO/FIXME in comments (js etc): default black-on-yellow was unreadable
" markdown: dim full-line background of ```bqn and ```js fences (syntax hl can't reach past EOL, so extmarks)
hi MdBqnBg ctermbg=235 guibg=#262626
let s:mdbqn = nvim_create_namespace('mdbqn')
fu! MdBqnBg()
  call nvim_buf_clear_namespace(0, s:mdbqn, 0, -1)
  let ls = getline(1, '$') | let inb = 0
  for i in range(len(ls))
    let o = ls[i] =~ '^\s*```\s*\(bqn\|js\)\s*$' | let inb = inb || o
    if inb | call nvim_buf_set_extmark(0, s:mdbqn, i, 0, #{line_hl_group: 'MdBqnBg'}) | endif
    if !o && ls[i] =~ '^\s*```\s*$' | let inb = 0 | endif
  endfor
endf
no <leader>ff <Cmd>call FmtBQN()<CR>
xn <leader>e "vy<Cmd>call ExpBQN(@v)<CR>
nn <leader>e <Cmd>call ExpBQN(getline('.'))<CR>

" Replace mode: hjkl/yubn navigate instead of typing
nn R <Cmd>set ve+=insert<CR>R
for [k, v] in items(#{j:'<Down>', k:'<Up>', h:'<Left>', l:'<Right>', n:'<Right><Down>', b:'<Left><Down>', u:'<Right><Up>', y:'<Left><Up>'})
  exe printf('ino <expr> %s mode()[0] ==# "R" ? "\%s" : "%s"', k, v, k)
endfor | unl k v

" ASCII art: paste any register (yy, V, <C-v>, "*) as a rectangle. assumes single-width chars, no tabs
" <leader>p: beside everything on the rows it covers, [count] spaces gap (default 2). <leader>P: overwrite at cursor
fu! PasteBlock(r, over, gap)
  let b = getreg(a:r, 1, 1) | let l0 = line('.')
  let c = a:over ? virtcol('.') - 1 : max(map(range(l0, min([l0 + len(b) - 1, line('$')])), 'strchars(getline(v:val))')) + a:gap
  for i in range(len(b))
    if l0 + i > line('$') | call append('$', '') | endif
    let s = getline(l0 + i) | let s .= repeat(' ', c - strchars(s))
    call setline(l0 + i, substitute(strcharpart(s, 0, c).b[i].strcharpart(s, c + strchars(b[i])), '\s\+$', '', ''))
  endfor
endf
nn <leader>p <Cmd>call PasteBlock(v:register, 0, v:count ? v:count : 2)<CR>
nn <leader>P <Cmd>call PasteBlock(v:register, 1, 0)<CR>
nn <leader>v <Cmd>let &ve = &ve =~ 'all' ? 'block' : 'all'<CR><Cmd>set ve?<CR>|                " toggle free cursor (move past EOL to place <leader>P)

aug Vimrc
  au!
  au BufRead,BufNewFile * if getline(1) =~ '^#!.*bqn$' | setf bqn | endif
  au BufRead,BufNewFile *.bqn setf bqn
  au FileType bqn call BqnSyn('')
  au FileType bqn setl sts=2 ts=2 sw=2 et cms=#%s
  au FileType markdown setl sts=2 ts=2 sw=2 et
  au FileType markdown call BqnSyn(' contained') | syn region mdbqn matchgroup=markdownCodeDelimiter start="^\s*```\s*bqn\s*$" end="^\s*```\s*$" keepend contains=@bqnAll
  au FileType,TextChanged,TextChangedI * if &ft ==# 'markdown' | call MdBqnBg() | endif
  au FileType yaml setl ai< ci< si<
  au ModeChanged *:R* sil! iunmap jk
  au ModeChanged R*:* ino jk <Esc>
  au InsertLeave * set ve-=insert
  au InsertLeave,TextChanged * sil! w
  au VimEnter * let r=GitRoot() | if r!='' | exe 'cd' fnameescape(r) | endif
  au VimEnter * nested clearjumps | call RestoreFocus()       " drop global main.shada jumps; jumplist comes only from the project shada
  au TextYankPost,VimLeave,FocusLost * call OnBlur()
  au FocusGained * call RestoreFocus()
  au VimEnter,FocusGained,BufEnter * let @/ = ''
aug END
