" miniVim 0.7.3 · Vim 8.2+ para terminal
set nocompatible
scriptencoding utf-8
let &runtimepath = escape($VIMRUNTIME, ', ')
let &packpath = &runtimepath
set nomodeline noexrc hidden mouse= backspace=indent,eol,start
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
" Desactivar también el borrado con clic derecho al activar el ratón de Vim.
let g:netrw_mousemaps = 0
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
  if exists('t:mini_zoom')
    return '%#TabLineSel# ZOOM %#TabLineFill# %t%m%=%#TabLine# Ctrl+W z Volver '
  endif
  let label = s:Label()
  if s:mode ==# 'compacto' || &columns < 70
    let title = &columns < 46 ? (s:choice ==# 'auto' ? 'A/' : '') . toupper(s:mode[0]) : label
    return '%#TabLineSel# ' . title . ' %#TabLineFill# %t%m%=%#TabLine# ' . tabpagenr() . '/' . tabpagenr('$') . ' '
  endif
  let bar = '%#TabLineSel# ' . (&columns >= 110 ? 'miniVim ' : '') . label . ' %#TabLineFill# '
  for t in range(1, tabpagenr('$'))
    let b = tabpagebuflist(t)[tabpagewinnr(t)-1]
    let name = fnamemodify(bufname(b), ':t')
    if getbufvar(b, '&buftype') ==# 'terminal'
      let name = getbufvar(b, 'mini_resume', 0) ? 'Codex · Retomar'
            \ : getbufvar(b, 'mini_codex', 0) ? 'Codex' : 'Terminal'
    elseif empty(name)
      let name = 'Nuevo'
    endif
    let bar .= (t == tabpagenr() ? '%#TabLineSel#' : '%#TabLine#') . '%' . t . 'T '
          \ . substitute(strcharpart(name, 0, 23), '%', '%%', 'g') . (getbufvar(b, '&modified') ? ' + ' : ' ') . '%T'
  endfor
  return bar . '%#TabLineFill#%=' . (&columns >= 125 ? ' F2 Árbol  F3 Abrir  F4 Terminal  F5 Git  ' : '') . 'F9 Ayuda  F10 Salir  Ctrl+W z Zoom  F12 Codex '
endfunction
set tabline=%!MiniBar()
" La preferencia es común a toda la sesión. Cada pestaña conserva su editor.
let s:modes = ['auto', 'compacto', 'intermedio', 'completo']
let s:choice = 'auto'
let s:busy = 0
function! s:Detect() abort
  if s:choice !=# 'auto' | return s:choice | endif
  if &columns < 80 || &lines < 20 | return 'compacto' | endif
  return &columns >= 110 && &lines >= 30 ? 'completo' : 'intermedio'
endfunction
let s:mode = s:Detect()
function! s:Label() abort
  return (s:choice ==# 'auto' ? 'auto/' : '') . s:mode
endfunction
function! s:Kind(b) abort
  if getbufvar(a:b, '&filetype') ==# 'netrw' | return 'tree' | endif
  if getbufvar(a:b, 'mini_codex', 0) | return 'codex' | endif
  if getbufvar(a:b, 'mini_shell', 0) | return 'shell' | endif
  if getbufvar(a:b, 'mini_help', 0) | return 'help' | endif
  let type = getbufvar(a:b, '&buftype')
  return empty(type) ? 'edit' : type
endfunction
function! s:Find(kind) abort
  for n in range(1, winnr('$'))
    if s:Kind(winbufnr(n)) ==# a:kind | return win_getid(n) | endif
  endfor
  return 0
endfunction
function! s:Remember() abort
  if s:Kind(bufnr('%')) ==# 'edit'
    let t:mini_editor = bufnr('%')
    let t:mini_view = winsaveview()
  endif
endfunction
function! s:Back() abort
  let b = get(t:, 'mini_editor', -1)
  if b > 0 && bufexists(b) && s:Kind(b) ==# 'edit'
    execute 'hide buffer ' . b
    call winrestview(get(t:, 'mini_view', {}))
  else
    hide enew
  endif
  setlocal winfixwidth< winfixheight< statusline< number<
endfunction
" Una vista temporal del mismo búfer conserva las divisiones y los procesos.
function! s:Unzoom() abort
  if !exists('t:mini_zoom') | return | endif
  let origin = t:mini_zoom
  unlet t:mini_zoom
  if winnr('$') != 1 || !win_id2tabwin(origin)[0] | return | endif
  let buf = bufnr('%')
  let view = winsaveview()
  tabclose
  if win_gotoid(origin) && bufnr('%') == buf && &buftype !=# 'terminal'
    call winrestview(view)
  endif
  redrawtabline
endfunction
function! s:Zoom(visual = 0) abort
  if exists('t:mini_zoom')
    call s:Unzoom()
  elseif winnr('$') > 1
    let origin = win_getid()
    let tree = filter(copy(w:), 'v:key =~# "^netrw"')
    -tab split
    let t:mini_zoom = origin
    call extend(w:, tree)
    if &ft ==# 'netrw' && maparg('<CR>', 'n') ==# '<Plug>NetrwLocalBrowseCheck'
      nmap <silent><buffer> <CR> :call <SID>Unzoom()<CR><Plug>NetrwLocalBrowseCheck
    endif
    redrawtabline
  else
    echo 'El panel ya ocupa toda la pantalla'
  endif
  if a:visual
    normal! gv
  elseif &buftype ==# 'terminal' && term_getstatus(bufnr('%')) =~# 'normal'
    normal! i
  endif
endfunction
nnoremap <silent> <C-W>z :call <SID>Zoom()<CR>
inoremap <silent> <C-W>z <C-\><C-O>:call <SID>Zoom()<CR>
xnoremap <silent> <C-W>z <Esc>:call <SID>Zoom(1)<CR>
nnoremap <silent> <Space>z :call <SID>Zoom()<CR>
tnoremap <silent> <C-W>z <C-W>:call <SID>Zoom()<CR>
function! s:Dismiss() abort
  call s:Unzoom()
  if winnr('$') == 1
    call s:Back()
  else
    hide
  endif
endfunction
function! s:Editor() abort
  if s:Kind(bufnr('%')) ==# 'edit' | return | endif
  let id = s:Find('edit')
  if id
    call win_gotoid(id)
  else
    call s:Back()
  endif
endfunction
function! s:Room() abort
  call s:Editor()
  call s:Remember()
  if s:mode !=# 'completo' && winnr('$') > 1
    hide only
  endif
endfunction
function! s:Expand() abort
  if s:mode ==# 'compacto'
    if winnr('$') > 1 | hide only | endif
    " Lexplore fija la segunda ventana como destino al abrir un archivo.
    let g:netrw_chgwin = 0
  endif
endfunction
function! s:Tree() abort
  let tree = s:Find('tree')
  if tree
    call win_gotoid(tree)
    call s:Dismiss()
    return
  endif
  call s:Room()
  let g:netrw_winsize = s:mode ==# 'intermedio' ? 32 : 26
  Lexplore
  call s:Expand()
endfunction
function! s:Split(vertical) abort
  call s:Editor()
  if s:mode ==# 'compacto'
    tab split
  elseif s:mode ==# 'intermedio' && winnr('$') == 2
        \ && count(map(tabpagebuflist(), 's:Kind(v:val)'), 'edit') == 2
    wincmd w
  else
    call s:Room()
    execute a:vertical ? 'vsplit' : 'split'
  endif
endfunction
function! s:Position(kind) abort
  if s:mode ==# 'compacto' | return | endif
  if a:kind ==# 'codex' && (&columns >= 120 || (s:mode ==# 'intermedio' && &columns >= 100))
    wincmd L
    execute 'vertical resize ' . min([82, &columns * 42 / 100])
  elseif a:kind ==# 'codex' || a:kind ==# 'shell'
    wincmd J
    execute 'resize ' . (a:kind ==# 'shell' ? min([10, &lines / 3]) : &lines / 2)
  endif
endfunction
function! s:Fit() abort
  if s:busy | return | endif
  let s:busy = 1
  try
    let s:mode = s:Detect()
    if exists('t:mini_zoom') | return | endif
    let g:netrw_chgwin = s:mode ==# 'compacto' ? 0 : 2
    let g:netrw_browse_split = s:mode ==# 'compacto' ? 0 : 4
    let key = [s:mode, &lines, &columns]
    if get(t:, 'mini_size', []) ==# key | return | endif
    let old = get(t:, 'mini_size', [''])[0]
    let t:mini_size = key
    let active = win_getid()
    let kind = s:Kind(bufnr('%'))
    if kind ==# 'terminal' | return | endif
    call s:Remember()
    let editor = s:Find('edit')
    if kind !=# 'edit' && editor
      call win_execute(editor, 'call ' . expand('<SID>') . 'Remember()')
    endif
    if s:mode ==# 'compacto'
      call s:Expand()
      return
    endif
    if s:mode ==# 'intermedio' && winnr('$') > 2
      let handles = map(range(1, winnr('$')), 'win_getid(v:val)')
      call remove(handles, index(handles, active))
      " Al reducir, priorizar el foco, el editor y los procesos interactivos.
      let keep = kind !=# 'edit' && editor ? editor : 0
      for k in ['codex', 'shell', 'edit', 'tree']
        if keep | break | endif
        for id in handles
          if s:Kind(winbufnr(win_id2win(id))) ==# k | let keep = id | break | endif
        endfor
      endfor
      for id in handles
        if id != keep && win_id2win(id) | call win_execute(id, 'hide') | endif
      endfor
    endif
    if old ==# 'compacto' && kind !=# 'edit' && !s:Find('edit')
      if kind ==# 'tree'
        rightbelow vnew
      else
        leftabove new
      endif
      call s:Back()
    endif
    if s:mode ==# 'completo' && old !=# 'completo' && !s:Find('tree') && s:Find('edit')
      call s:Tree()
    endif
    if s:Find('tree') && old ==# 'compacto'
      call win_execute(s:Find('tree'), 'vertical resize ' . (&columns / 4))
    endif
    for tool in ['shell', 'codex']
      let id = s:Find(tool)
      if id && winnr('$') > 1
        call win_gotoid(id)
        call s:Position(tool)
      endif
    endfor
    if win_id2win(active) | call win_gotoid(active) | endif
  finally
    let s:busy = 0
    redrawtabline
  endtry
endfunction
function! s:Mode(name) abort
  if empty(a:name)
    echo s:Label() . '  ' . &columns . ' × ' . &lines
    return
  endif
  if index(s:modes, a:name) < 0
    echo 'Uso: Modo auto | compacto | intermedio | completo'
    return
  endif
  let s:choice = a:name
  call s:Unzoom()
  call s:Fit()
endfunction
function! s:Modes(lead, line, pos) abort
  return filter(copy(s:modes), 'stridx(v:val, a:lead) == 0')
endfunction
command! -nargs=? -complete=customlist,<SID>Modes Modo call <SID>Mode(<q-args>)
function! s:NextMode() abort
  call s:Mode(s:modes[(index(s:modes, s:choice)+1) % len(s:modes)])
endfunction
nnoremap <silent> <Space>m :call <SID>NextMode()<CR>
nnoremap <silent> <Space>a :Modo auto<CR>
nnoremap <silent> <Space>1 :Modo compacto<CR>
nnoremap <silent> <Space>2 :Modo intermedio<CR>
nnoremap <silent> <Space>3 :Modo completo<CR>
function! s:ToggleMouse() abort
  let &mouse = empty(&mouse) ? 'a' : ''
  echo empty(&mouse) ? 'Ratón: selección del terminal' : 'Ratón: navegación en Vim'
endfunction
nnoremap <silent> <Space>y :call <SID>ToggleMouse()<CR>
augroup miniVim
  autocmd!
  autocmd VimEnter,VimResized * call <SID>Fit()
  autocmd TabEnter * if exists('t:mini_size') | call <SID>Fit() | else | let t:mini_size = [s:mode, &lines, &columns] | endif
  autocmd FileType netrw,qf setlocal nonumber
  autocmd FileType netrw nnoremap <buffer> <silent> <F2> :call <SID>Tree()<CR>
  autocmd FileType python setlocal expandtab shiftwidth=4 softtabstop=4
  autocmd FileType yaml,json,javascript,typescript,vue setlocal expandtab shiftwidth=2 softtabstop=2
augroup END
let s:jobs = {'shell': -1, 'codex': -1, 'resume': -1}
function! s:Cleanup(b, timer) abort
  if bufnr('%') == a:b | call s:Unzoom() | endif
  " Evitar que exit o /quit cierre la última ventana de la pestaña.
  for id in win_findbuf(a:b)
    call win_execute(id, 'call ' . expand('<SID>') . 'Dismiss()')
  endfor
  if bufexists(a:b) && getbufvar(a:b, '&buftype') ==# 'terminal'
    execute 'silent! bwipeout ' . a:b
  endif
endfunction
function! s:Exited(kind, job, status) abort
  let b = s:jobs[a:kind]
  if b > 0 && bufexists(b) && term_getjob(b) is a:job
    let s:jobs[a:kind] = -1
    call timer_start(20, function('s:Cleanup', [b]))
  endif
endfunction
function! s:Panel(kind) abort
  call s:Unzoom()
  let is_codex = a:kind !=# 'shell'
  let b = s:jobs[a:kind]
  let win = b > 0 ? bufwinid(b) : -1
  if win > 0
    call win_gotoid(win)
    call s:Dismiss()
    let prev = get(t:, 'prev_' . a:kind, 0)
    if prev && win_id2win(prev) | call win_gotoid(prev) | endif
    if is_codex | checktime | endif
    return
  endif
  let running = b > 0 && bufexists(b) && term_getstatus(b) =~# 'running'
  if is_codex && !running && !executable('codex')
    echohl WarningMsg
    echo 'Falta Codex CLI en PATH. Consulta el README de miniVim.'
    echohl None
    return
  endif
  " Un solo panel visible. Cada proceso conserva su conversación y borrador.
  if is_codex
    let other = s:Find('codex')
    if other
      call win_gotoid(other)
      call s:Dismiss()
    endif
  endif
  call s:Room()
  let t:['prev_' . a:kind] = win_getid()
  execute running ? 'botright sbuffer ' . b : 'botright new'
  if !running
    let cmd = is_codex ? ['codex'] : [&shell]
    if is_codex && $MINIVIM_CODEX_NO_DAEMON ==# '1'
      call add(cmd, '--no-daemon')
    endif
    if a:kind ==# 'resume'
      call extend(cmd, ['resume', '--all', '--include-non-interactive'])
    endif
    let b = term_start(cmd, {'curwin':1, 'cwd':s:root, 'exit_cb':function('s:Exited', [a:kind])})
    if b <= 0
      close
      echoerr 'No se pudo iniciar ' . cmd[0]
      return
    endif
    let s:jobs[a:kind] = b
    call setbufvar(b, 'mini_' . a:kind, 1)
  endif
  if is_codex
    let b:mini_codex = 1
    let &l:statusline = a:kind ==# 'resume'
          \ ? ' Codex · Retomar  |  Mayús+F12 ocultar  |  /quit salir'
          \ : ' Codex  |  F12 ocultar  |  /quit salir'
  endif
  call s:Expand()
  call s:Position(is_codex ? 'codex' : 'shell')
  " Tras Ctrl-W N y Espacio r, recuperar la entrada de la terminal al volver.
  if is_codex && running && term_getstatus(b) =~# 'normal'
    normal! i
  endif
endfunction
command! Codex call <SID>Panel('codex')
command! CodexResume call <SID>Panel('resume')
nnoremap <silent> <Space>c :Codex<CR>
nnoremap <silent> <Space>r :CodexResume<CR>
let s:gitwin = 0
function! s:Git() abort
  let origin = win_getid()
  if s:gitwin && win_gotoid(s:gitwin)
    let b:mini_git_origin = origin
    return
  endif
  call system('git -C ' . shellescape(s:root) . ' rev-parse --show-toplevel 2>/dev/null')
  if v:shell_error | echo 'Esta carpeta no pertenece a un repositorio Git' | return | endif
  tabnew
  call term_start(['tig','status'], {'curwin':1, 'cwd':s:root, 'term_finish':'close'})
  let s:gitwin = win_getid()
  let b:mini_git_origin = origin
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
    call s:Room()
    botright copen 8
    call s:Expand()
    nnoremap <silent><buffer> q :call <SID>Dismiss()<CR>
    nnoremap <silent><buffer> <CR> :call <SID>Result(line('.'))<CR>
    if len(hits) > 300 | echo 'Primeros 300 resultados. Afina la búsqueda.' | endif
  endif
endfunction
function! s:Result(n) abort
  call s:Dismiss()
  call s:Editor()
  execute 'cc ' . a:n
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
function! s:Pending() abort
  " Una terminal activa también puede aparecer marcada como modificada.
  return filter(getbufinfo({'bufmodified': 1}), 'getbufvar(v:val.bufnr, "&buftype") !=# "terminal"')
endfunction
function! s:Quit() abort
  let pending = s:Pending()
  let running = len(filter(term_list(), 'term_getstatus(v:val) =~# "running"'))
  if empty(pending) && !running
    qall
    return
  endif
  let msg = ['¿Salir de miniVim?']
  if !empty(pending)
    call add(msg, 'Documentos sin guardar: ' . len(pending))
  endif
  if running
    call add(msg, 'Se cerrarán las terminales activas (' . running . ') y sus procesos.')
  endif
  let choices = empty(pending) ? "&Cancelar\n&Salir" : "&Cancelar\n&Guardar y salir\n&Descartar y salir"
  let choice = confirm(join(msg, "\n"), choices, 1)
  if choice <= 1 | return | endif
  if choice == 2 && !empty(pending)
    for doc in pending
      if empty(doc.name)
        execute 'hide buffer ' . doc.bufnr
        let path = input('Guardar como (Intro para cancelar): ', '', 'file')
        if empty(path) | return | endif
        execute 'saveas ' . fnameescape(path)
      endif
    endfor
    wall
  endif
  " No descartar cambios si una escritura falla o aparece otro documento.
  if choice == 3 || empty(s:Pending())
    qall!
  endif
endfunction
nnoremap <silent> <Space>q :call <SID>Quit()<CR>
xnoremap <silent> <F10> <Esc>:call <SID>Quit()<CR>
function! s:Help() abort
  call s:Room()
  botright new
  let b:mini_help = 1
  setlocal buftype=nofile bufhidden=wipe noswapfile nonumber nobuflisted wrap linebreak
  call setline(1, [
    \ ' miniVim 0.7.3    F9 o Espacio h ayuda    q o F9 volver',
    \ ' Ctrl+W z  Maximizar o restaurar cualquier panel',
    \ '            También F11 o, en modo normal, Espacio z',
    \ ' Ctrl+W w  Siguiente panel    Ctrl+W h/j/k/l  Moverse',
    \ ' F10 o Espacio q  Salir de miniVim',
    \ ' F2 o Espacio b  Árbol    Intro abrir    % crear archivo',
    \ '                 d crear carpeta    R renombrar',
    \ ' F3, Ctrl+P o Espacio p  Buscar archivo',
    \ ' F8 o Espacio f  Buscar texto    Intro abrir    q cerrar lista',
    \ ' Esc Esc  Quitar el resaltado de búsqueda en modo normal',
    \ ' F4  Mostrar u ocultar terminal    exit terminar',
    \ ' F12 o Espacio c  Mostrar u ocultar Codex    /quit salir',
    \ ' Mayús+F12 o Espacio r  Historial de Codex    :CodexResume',
    \ ' F5 o Espacio g  Alternar Tig    u preparar/retirar',
    \ '                 C crear commit    q salir de Tig',
    \ ' F6 / F7  Columnas / filas    En compacto, otra pestaña',
    \ ' i escribir    Esc modo normal    Espacio s o :w guardar',
    \ ' Los atajos con Espacio se usan en modo normal.',
    \ ' En la terminal, Ctrl+W N para navegar, i para escribir.',
    \ ' Espacio y  Alternar selección local y ratón de Vim',
    \ ' Espacio m  Rotar modos    Espacio 1/2/3  Fijar modo',
    \ ' Espacio a  Modo automático    :Modo consultar',
    \ ' Espacio t  Nueva pestaña    gt siguiente    gT anterior',
    \ ' :tabedit archivo  Abrir en otra pestaña',
    \ ' :Recordar guardar lista    :Reabrir recuperar en pestañas',
    \ ' :ls listar    :b N ir al N    :bn siguiente    :bp anterior'])
  setlocal nomodifiable
  nnoremap <buffer> q :call <SID>Dismiss()<CR>
  nnoremap <buffer> <F9> :call <SID>Dismiss()<CR>
  resize 14
  call s:Expand()
endfunction
" Las acciones se ejecutan en Vim, sin enviar la tecla al proceso del panel.
let s:actions = {
      \ 'F2': function('s:Tree'), 'F3': function('s:Search', [1]),
      \ 'F4': function('s:Panel', ['shell']), 'F5': function('s:Git'),
      \ 'F6': function('s:Split', [1]), 'F7': function('s:Split', [0]),
      \ 'F8': function('s:Search', [0]), 'F9': function('s:Help'),
      \ 'F10': function('s:Quit'), 'F11': function('s:Zoom'),
      \ 'F12': function('s:Panel', ['codex']),
      \ 'S-F12': function('s:Panel', ['resume'])}
function! s:FunctionKey(key) abort
  " Mantener Tig en su pestaña al abrir una herramienta en la de origen.
  if a:key !=# 'F10' && a:key !=# 'F11'
    call s:Unzoom()
    if exists('b:mini_git_origin')
      if !win_gotoid(b:mini_git_origin) | tabnew | endif
      if a:key ==# 'F5' | return | endif
    endif
  endif
  call s:actions[a:key]()
endfunction
" Algunos terminales identifican Mayús+F12 como F24.
if &term =~# '^\%(screen\|tmux\)'
  execute "set <F24>=\<Esc>[24;2~"
endif
let s:actions.F24 = s:actions['S-F12']
" Algunos perfiles envían ESC [34~. Reconocer la secuencia completa sin
" mapear Esc en modo terminal ni sustituir la secuencia de F12.
execute "set <t_zR>=\<Esc>[34~"
let s:actions.t_zR = s:actions['S-F12']
for s:key in keys(s:actions)
  let s:lhs = '<' . s:key . '> '
  let s:rhs = ":call <SID>FunctionKey('" . s:key . "')<CR>"
  execute 'nnoremap <silent> ' . s:lhs . s:rhs
  execute 'inoremap <silent> ' . s:lhs . '<Esc>' . s:rhs
  execute 'tnoremap <silent> ' . s:lhs . '<C-W>' . s:rhs
endfor
unlet s:key s:lhs s:rhs
nmap <Space>b <F2>
nmap <Space>p <F3>
nmap <Space>g <F5>
nmap <Space>f <F8>
nmap <Space>h <F9>
nnoremap <Space>s :write<CR>
nnoremap <Space>t :tabnew<CR>
nmap <C-p> <F3>
nnoremap <silent> <Esc><Esc> :nohlsearch<CR>
