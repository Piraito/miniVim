" miniVim 0.2.0 · Vim 8.2+ para terminal
set nocompatible
scriptencoding utf-8
let &runtimepath = escape($VIMRUNTIME, ', ')
let &packpath = &runtimepath
set nomodeline noexrc hidden mouse=a backspace=indent,eol,start
set number nowrap splitright splitbelow laststatus=2 showtabline=2
set wildmenu ignorecase smartcase incsearch hlsearch shortmess+=I
set autoindent expandtab shiftwidth=4 softtabstop=4 tabstop=4
set ttimeout ttimeoutlen=80 scrolloff=3 sidescrolloff=5 signcolumn=no
set background=dark
set termwinscroll=3000
let s:root = empty($MINIVIM_ROOT) ? getcwd() : $MINIVIM_ROOT
let s:state = expand('~/.local/state/minivim')
call mkdir(s:state . '/swap', 'p', 0700)
let &directory = escape(s:state . '/swap//', ', ')
let s:session = s:state . '/' . sha256(s:root) . '.json'
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 26
let g:netrw_browse_split = 4
let g:netrw_altv = 1
let g:netrw_keepdir = 1
let g:netrw_dirhistmax = 0
let g:netrw_home = s:state
let g:netrw_list_hide = '\(^\|/\)\.git/$,\(^\|/\)\.venv/$,\(^\|/\)__pycache__/$'
if filereadable($VIMRUNTIME . "/plugin/netrwPlugin.vim")
  runtime plugin/netrwPlugin.vim
else
  packadd netrw
endif
filetype plugin indent on
syntax enable
if &t_Co >= 256
  highlight Normal ctermfg=252 ctermbg=234
  highlight LineNr ctermfg=103 ctermbg=235
  highlight Comment ctermfg=109
  highlight String ctermfg=150
  highlight Statement ctermfg=177
  highlight Identifier ctermfg=117 cterm=NONE
  highlight VertSplit ctermfg=238 ctermbg=238 cterm=NONE
  highlight TabLineFill ctermbg=235 cterm=NONE
  highlight TabLine ctermfg=250 ctermbg=237 cterm=NONE
  highlight TabLineSel ctermfg=233 ctermbg=80 cterm=bold
  highlight StatusLine ctermfg=233 ctermbg=110 cterm=bold
  highlight StatusLineNC ctermfg=250 ctermbg=238 cterm=NONE
  highlight Search ctermbg=221 ctermfg=233
endif
set statusline=\ %<%f\ %m%r%=%y\ \ %l:%c
function! MiniBar() abort
  let bar = '%#TabLineSel# miniVim %#TabLineFill# '
  for t in range(1, tabpagenr('$'))
    let b = tabpagebuflist(t)[tabpagewinnr(t)-1]
    let name = fnamemodify(bufname(b), ':t')
    if getbufvar(b, '&buftype') ==# 'terminal'
      let name = getbufvar(b, 'mini_codex', 0) ? 'Codex' : 'Terminal'
    elseif empty(name)
      let name = 'Nuevo'
    endif
    let bar .= (t == tabpagenr() ? '%#TabLineSel#' : '%#TabLine#') . '%' . t . 'T '
          \ . substitute(strcharpart(name, 0, 23), '%', '%%', 'g') . (getbufvar(b, '&modified') ? ' + ' : ' ') . '%T'
  endfor
  return bar . '%#TabLineFill#%=' . (&columns >= 75 ? ' F2 Árbol  F3 Abrir  F4 Terminal  F5 Git  ' : '') . 'F9 Ayuda  F12 Codex '
endfunction
set tabline=%!MiniBar()
function! s:Tree() abort
  Lexplore
endfunction
function! s:Editor() abort
  if &buftype ==# '' && &filetype !=# 'netrw' | return | endif
  for w in getwininfo()
    if w.tabnr == tabpagenr() && getbufvar(w.bufnr, '&buftype') ==# '' && getbufvar(w.bufnr, '&filetype') !=# 'netrw'
      call win_gotoid(w.winid)
      return
    endif
  endfor
  rightbelow vnew
endfunction
function! s:Start() abort
  if &columns >= 90 && &filetype !=# 'netrw'
    call s:Tree()
    call s:Editor()
  endif
endfunction
augroup miniVim
  autocmd!
  autocmd VimEnter * call <SID>Start()
  autocmd FileType netrw,qf setlocal nonumber
  autocmd FileType netrw nnoremap <buffer> <silent> <F2> :call <SID>Tree()<CR>
  autocmd FileType python setlocal expandtab shiftwidth=4 softtabstop=4
  autocmd FileType yaml,json,javascript,typescript,vue setlocal expandtab shiftwidth=2 softtabstop=2
augroup END
let s:term = -1
function! s:Terminal() abort
  let prev = get(t:, 'mini_prev', 0)
  let win = s:term > 0 ? bufwinid(s:term) : -1
  if s:term > 0 && win > 0
    if winnr('$') > 1
      call win_execute(win, 'hide')
      if prev > 0 && win_id2win(prev) | call win_gotoid(prev) | endif
    endif
    return
  endif
  let t:mini_prev = win_getid()
  if s:term > 0 && bufexists(s:term) && term_getstatus(s:term) =~# 'running'
    execute 'botright sbuffer ' . s:term
    resize 10
  else
    botright 10new
    let s:term = term_start([&shell], {'curwin':1, 'cwd':s:root, 'term_finish':'close'})
    if s:term <= 0 | echoerr 'No se pudo abrir la terminal' | endif
  endif
endfunction
" Una sesión de Codex por instancia, separada del shell de F4.
let s:codex = -1
function! s:Codex() abort
  let win = s:codex > 0 ? bufwinid(s:codex) : -1
  if win > 0
    if winnr('$') == 1 | leftabove new | endif
    if win_id2win(win) | call win_execute(win, 'hide') | endif
    let prev = get(t:, 'codex_prev', 0)
    if win_id2win(prev) | call win_gotoid(prev) | endif
    checktime
    return
  endif
  let running = s:codex > 0 && bufexists(s:codex) && term_getstatus(s:codex) =~# 'running'
  if !running && !executable('codex')
    echohl WarningMsg
    echo 'Falta Codex CLI en PATH. Consulta el README de miniVim.'
    echohl None
    return
  endif
  let t:codex_prev = win_getid()
  let side = &columns >= 120
  let placement = side ? 'botright vertical ' : 'botright '
  execute placement . (running ? 'sbuffer ' . s:codex : 'new')
  if side
    execute 'vertical resize ' . min([82, &columns * 42 / 100])
  else
    execute 'resize ' . max([8, &lines / 2])
  endif
  if !running
    let s:codex = term_start(['codex'], {'curwin':1, 'cwd':s:root, 'term_finish':'close'})
    if s:codex <= 0
      close
      echoerr 'No se pudo iniciar Codex CLI'
      return
    endif
    let b:mini_codex = 1
  endif
  let &l:statusline = ' Codex  |  F12 ocultar  |  /quit salir'
endfunction
command! Codex call <SID>Codex()
nnoremap <silent> <F12> :Codex<CR>
inoremap <silent> <F12> <Esc>:Codex<CR>
tnoremap <silent> <F12> <C-W>:Codex<CR>
nnoremap <silent> <Space>c :Codex<CR>
function! s:Git() abort
  call system('git -C ' . shellescape(s:root) . ' rev-parse --show-toplevel 2>/dev/null')
  if v:shell_error | echo 'Esta carpeta no pertenece a un repositorio Git' | return | endif
  tabnew
  call term_start(['tig','status'], {'curwin':1, 'cwd':s:root, 'term_finish':'close'})
endfunction
function! s:Search(files) abort
  let q = input(a:files ? 'Nombre parcial del archivo: ' : 'Texto literal: ')
  if empty(q) | return | endif
  let cmd = "rg --no-config --color never --hidden -g '!.git' -g '!.venv' -g '!node_modules' -g '!__pycache__' "
  if a:files
    let cmd .= '--files . | grep -iF -- ' . shellescape(q)
  else
    let cmd .= '--vimgrep -F -i -- ' . shellescape(q) . ' .'
  endif
  let hits = systemlist('cd ' . shellescape(s:root) . ' && ' . cmd . ' | head -n 301')
  if empty(hits) | echo 'Sin coincidencias' | return | endif
  let items = []
  for hit in hits[:299]
    let m = a:files ? [hit,hit,1,1,''] : matchlist(hit, '^\(.\{-}\):\(\d\+\):\(\d\+\):\(.*\)$')
    if !empty(m)
      call add(items, {'filename':s:root . '/' . m[1], 'lnum':m[2]+0, 'col':m[3]+0, 'text':strcharpart(m[4],0,250)})
    endif
  endfor
  if empty(items) | echo 'No hay resultados legibles' | return | endif
  call s:Editor()
  call setqflist([], ' ', {'items':items,'title':q})
  if len(items) == 1
    cfirst
  else
    botright copen 8
    nnoremap <silent><buffer> q :cclose<CR>
    if len(hits) > 300 | echo 'Primeros 300 resultados. Afina la búsqueda.' | endif
  endif
endfunction
function! s:Save() abort
  let paths = []
  for b in getbufinfo({'buflisted':1})
    if !empty(b.name) && filereadable(b.name) && getbufvar(b.bufnr, '&buftype') ==# ''
      call add(paths, [b.name,b.lnum])
    endif
  endfor
  if empty(paths) | echo 'No hay archivos en disco para recordar' | return | endif
  call writefile([json_encode(paths)], s:session)
  echo 'Archivos recordados: ' . len(paths)
endfunction
function! s:Restore() abort
  if !filereadable(s:session) | echo 'Guarda primero la lista con :Recordar' | return | endif
  let paths = json_decode(join(readfile(s:session)))
  for [path,lnum] in paths
    if filereadable(path)
      execute 'tabedit ' . fnameescape(path)
      call cursor(lnum,1)
    endif
  endfor
endfunction
command! Recordar call <SID>Save()
command! Reabrir call <SID>Restore()
function! s:Help() abort
  botright new
  setlocal buftype=nofile bufhidden=wipe noswapfile nonumber nobuflisted
  call setline(1, [
    \ ' miniVim  0.2    |    q para volver',
    \ ' i escribir    Esc modo normal     :w guardar     :qa salir',
    \ ' F2 árbol      Intro abrir         % crear     d carpeta     R renombrar',
    \ ' F3 archivo    F8 buscar texto     Intro ir al resultado     q cerrar lista',
    \ ' F4 terminal   F4 ocultar/mostrar  Ctrl-W w cambiar panel     exit terminar',
    \ ' F12 o Espacio c    Codex    F12 ocultar y volver    /quit salir',
    \ ' F5 Tig        u preparar/retirar  C commit    q volver       h ayuda de Tig',
    \ ' F6 columnas   F7 filas            Ctrl-W w cambiar panel    :q cerrar panel',
    \ ' Espacio t pestaña nueva    gt siguiente    gT anterior    :tabedit archivo',
    \ ' Espacio s guardar    Espacio p archivo    Espacio f buscar    Espacio g Git',
    \ ' :Recordar guarda la lista de archivos     :Reabrir recupera en pestañas',
    \ ' :ls ver archivos    :b N ir al número N    :bn siguiente    :bp anterior'])
  setlocal nomodifiable
  nnoremap <buffer> q :close<CR>
  nnoremap <buffer> <F9> :close<CR>
  resize 12
endfunction
nnoremap <silent> <F2> :call <SID>Tree()<CR>
nnoremap <silent> <F3> :call <SID>Search(1)<CR>
nnoremap <silent> <F4> :call <SID>Terminal()<CR>
tnoremap <silent> <F4> <C-W>:call <SID>Terminal()<CR>
nnoremap <silent> <F5> :call <SID>Git()<CR>
nnoremap <silent> <F6> :call <SID>Editor()<Bar>vsplit<CR>
nnoremap <silent> <F7> :call <SID>Editor()<Bar>split<CR>
nnoremap <silent> <F8> :call <SID>Search(0)<CR>
nnoremap <silent> <F9> :call <SID>Help()<CR>
for s:n in range(2,9)
  execute 'imap <F' . s:n . '> <Esc><F' . s:n . '>'
endfor
nmap <Space>b <F2>
nmap <Space>p <F3>
nmap <Space>g <F5>
nmap <Space>f <F8>
nmap <Space>h <F9>
nnoremap <Space>s :write<CR>
nnoremap <Space>t :tabnew<CR>
nnoremap <C-p> :call <SID>Search(1)<CR>
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>
