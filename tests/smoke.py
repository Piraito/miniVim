"""Prueba en un pseudoterminal con un HOME y un repositorio efímeros."""
import fcntl
import struct
import json
import os
from pathlib import Path
import pty
import select
import shutil
import subprocess
import tempfile
import termios
import time
import signal

SHIFT_F12 = b'\x1b[24;2~'
SHIFT_F12_ALT = b'\x1b[34~'
RESUME = 'resume --all --include-non-interactive'
BASE = Path(__file__).resolve().parents[1]
F = {2:b'\x1bOQ', 3:b'\x1bOR', 4:b'\x1bOS', 5:b'\x1b[15~', 6:b'\x1b[17~',
     7:b'\x1b[18~', 8:b'\x1b[19~', 9:b'\x1b[20~', 10:b'\x1b[21~',
     11:b'\x1b[23~', 12:b'\x1b[24~'}


def send(keys, delay=0.11):
    if keys:
        os.write(fd, keys if isinstance(keys, bytes) else keys.encode('utf-8'))
    end = time.monotonic() + delay
    while time.monotonic() < end and select.select([fd], [], [], max(0, end-time.monotonic()))[0]:
        try:
            trace.extend(os.read(fd, 65536))
        except OSError:
            break


def check(expr, expected, terminal=False):
    result = home / 'result'
    result.unlink(missing_ok=True)
    send(("\x17" if terminal else "") + ":call writefile([json_encode(" + expr + ")], $HOME.'/result')\r")
    for _ in range(50):
        if result.exists() and result.stat().st_size:
            break
        send('', 0.06)
    assert result.exists(), (expr, bytes(trace[-600:]))
    actual = json.loads(result.read_text())
    assert actual == expected, (expr, actual, expected, bytes(trace[-600:]))
    print('OK', expr, actual, flush=True)


def check_launcher(exe):
    with tempfile.TemporaryDirectory(prefix='miniVim test ') as folder:
        root = Path(folder)
        tools = root / 'bin'
        tools.mkdir()
        for cmd in 'bash dirname readlink vim git tig rg uname sort sed'.split():
            (tools / cmd).symlink_to(shutil.which(cmd))
        env = dict(os.environ, HOME=folder, PATH=str(tools))

        def report(**options):
            return subprocess.check_output([exe, '--check'], env={**env, **options}, text=True)

        assert 'no encontrado' in report()
        extensions = root / '.vscode-server/extensions'
        for version in ('1.9', '1.10', '1.11'):
            cli = extensions / f'openai.chatgpt-{version}/bin/linux-{os.uname().machine}/codex'
            cli.parent.mkdir(parents=True)
            cli.touch(mode=0o600 if version == '1.11' else 0o700)
        detected = report()
        assert 'openai.chatgpt-1.10/' in detected and '--no-daemon' in detected, detected
        assert '--no-daemon' not in report(MINIVIM_CODEX_NO_DAEMON='0')
        (tools / 'codex').touch(mode=0o700)
        standalone = report()
        assert str(tools / 'codex') in standalone and '--no-daemon' not in standalone
        print('OK · Detección de la extensión y prioridad de la CLI independiente')


def check_zoom(terminal=False):
    prefix = b'\x17' if terminal else b''
    send(prefix + b":let g:before = [win_getid(), winlayout(), winrestcmd(), tabpagenr('$')]\r")
    send(b'\x17z', 0.25)
    check("[winnr('$'), winwidth(0) == &columns, exists('t:mini_zoom')]", [1, 1, 1], terminal)
    if terminal:
        check("term_getsize(bufnr('%')) == [winheight(0), &columns]", 1, True)
    send(b'\x17z', 0.25)
    check("[win_getid(), winlayout(), winrestcmd(), tabpagenr('$')] == g:before", 1, terminal)


with tempfile.TemporaryDirectory() as tmp:
    home = Path(tmp)
    project = home / 'Proyecto de audio'
    project.mkdir()
    os.environ.update(HOME=tmp, TERM=os.getenv('MINIVIM_TEST_TERM', 'xterm-256color'), SHELL='/bin/bash', LANG='C.UTF-8',
                      GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null')
    os.environ.pop('MINIVIM_CODEX_NO_DAEMON', None)
    (home / '.vimrc').write_text('let g:external_rc = 1\n')
    (project / 'voz prueba.py').write_text('print("hola")\n')
    (project / 'guía.md').write_text('hola\n')
    (project / '.venv').mkdir()
    (project / '.venv' / 'oculto.py').write_text('hola\n')
    subprocess.run(['git', 'init', '-q', str(project)], check=True)
    subprocess.run(['bash', str(BASE/'instalar.sh')], check=True)
    exe = home / '.local/bin/minivim'
    check_launcher(exe)
    trace = bytearray()
    cols = int(os.getenv('MINIVIM_TEST_COLS', '112'))
    pid, fd = pty.fork()
    if pid == 0:
        fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack('HHHH', 34, cols, 0, 0))
        os.execv(str(exe), [str(exe), str(project)])
    try:
        send('', 0.8)
        check("[winnr('$'), &ft, exists('g:external_rc')]", [2,'',0])
        # El mismo atajo conserva el punto de inserción y la selección.
        send('iuna zona\x17z de\x17z prueba\x1b', 0.3)
        check("[getline('.'), winnr('$')]", ['una zona de prueba', 2])
        send('0vll\x17z\x17zy', 0.3)
        check("[@0, winnr('$')]", ['una', 2])
        send(':set nomodified | enew\r')
        # Copia local por defecto. El clic derecho nunca debe invocar NetrwLocalRm.
        check('&mouse', '')
        send(' y')
        send(':1wincmd w\r')
        check("[&ft, &mouse, maparg('<RightMouse>', 'n'), maparg('<RightMouse>', 'x')]",
              ['netrw', 'a', '', ''])
        send(' y')
        check('&mouse', '')
        send(b'\x17l')
        send(F[2])
        check("winnr('$')", 1)
        # El panel de Bash captura las funciones sin consumir el comando a medias.
        for mode, windows in [('completo', 3), ('intermedio', 2), ('compacto', 1)]:
            if mode != 'completo':
                send(':Modo ' + mode + '\r')
            send(F[4], 0.3)
            check('&mouse', '', True)
            send('echo ' + mode)
            if mode != 'compacto':
                check_zoom(True)
                if mode == 'completo':
                    # Restaurar una selección sin enviar teclas a Bash.
                    send(b'\x17N$vh\x17z\x17zy', 0.4)
                    check('@0', 'to')
                    send('i')
            else:
                send(F[11])
                check("tabpagenr('$')", 1, True)
            send(F[2], 0.25)
            check("[&ft, winnr('$'), len(term_list()), &mouse]", ['netrw', windows, 1, ''])
            send(F[2])
            send(b'\x17j' if mode == 'completo' else F[4])
            check('&mouse', '', True)
            send(' intacto > estado.txt\r', 0.25)
            assert (project/'estado.txt').read_text() == mode + ' intacto\n', bytes(trace[-600:])
            send(F[4])
            check('&buftype', '')
        send(F[4])
        send(F[3] + b'voz\r', 0.25)
        check("expand('%:t')", 'voz prueba.py')
        send(F[4])
        send(F[8] + b'hola\r', 0.25)
        check("[&ft, len(getqflist())]", ['qf', 2])
        send('q')
        send(F[4])
        send(F[9])
        check("get(b:, 'mini_help', 0)", 1)
        send(F[9])
        for key in [6, 7]:
            send(F[4])
            send(F[key])
            check("[tabpagenr('$'), &buftype]", [2, ''])
            send(':tabclose\r')
        send(F[4])
        send(F[5], 0.6)
        check("[tabpagenr('$'), len(term_list())]", [2, 2], True)
        send(F[10])
        send('c')
        check("[exists('b:mini_git_origin'), len(term_list())]", [1, 2], True)
        send(F[5])
        check("get(b:, 'mini_shell', 0)", 1, True)
        send(F[5])
        send(F[2], 0.25)
        check("[&ft, tabpagenr('$'), len(term_list())]", ['netrw', 2, 2])
        send(F[5])
        send('q', 0.35)
        check("[&ft, tabpagenr('$')]", ['netrw', 1])
        send(F[2])
        send(F[4])
        send('exit\r', 0.3)
        check('len(term_list())', 0)
        send(':Modo auto\r')
        send(F[2])
        check("winnr('$')", 1)
        send(F[2])
        check("winnr('$')", 2)
        send(':1wincmd w\r')
        check('&ft', 'netrw')
        check_zoom()
        send(' z')
        check("[&ft, winnr('$')]", ['netrw', 1])
        send('/guía\r\r', 0.3)
        check("[expand('%:t'), winnr('$'), tabpagenr('$')]", ['guía.md', 2, 1])
        send(F[3] + b'voz\r', 0.25)
        check("[expand('%:t'), &ft]", ['voz prueba.py','python'])
        send('/hola\r')
        check('v:hlsearch', 1)
        send(b'\x1b\x1b', 0.25)
        check('[v:hlsearch, @/]', [0, 'hola'])
        send('Go# nueva línea\x1b', 0.2)
        send(' s')
        check('&modified', 0)
        assert 'nueva línea' in (project / 'voz prueba.py').read_text()
        send(F[6])
        check("winnr('$')", 3)
        send(F[7])
        check("winnr('$')", 4)
        check_zoom()
        send(' z')
        send('Go# zoom\x1b', 0.2)
        send(F[11])
        check("[winnr('$'), getline('.'), &modified]", [4, '# zoom', 1])
        send('u')
        send(':close\r:close\r')
        send(F[8]+b'hola\r', 0.25)
        check("[&ft, len(getqflist())]", ['qf',2])
        send('q')
        send(F[9])
        check("getline(1) =~ 'miniVim'", 1)
        for shortcut in ('Espacio b', 'Ctrl+P', 'Espacio h', 'Ctrl+W z', 'F11', 'Espacio z', 'Esc Esc'):
            check("stridx(join(getline(1, '$')), '" + shortcut + "') >= 0", 1)
        check_zoom()
        send('q')
        send(':Recordar\r:Reabrir\r')
        check("tabpagenr('$') >= 2", 1)
        send(F[4], 0.3)
        send("var=ok\r")
        send(F[4])
        check('[&buftype, &mouse]', ['', ''])
        # Se prueba el panel sin conectar a un servicio ni usar credenciales.
        send(":let g:origpath = $PATH | let $PATH = $HOME\r")
        send(F[12])
        check("len(term_list())", 1)
        send(' r')
        check("len(term_list())", 1)
        fake = home / 'codex'
        fake.write_text(
            '#!/bin/sh\n'
            'echo "$#:$*" >> "$HOME/args.log"\n'
            'echo "$$ $PWD" >> "$HOME/start.log"\n'
            'while read -r line; do\n'
            '  [ "$line" = /quit ] && exit 0\n'
            '  echo "$$ $line" >> "$HOME/input.log"\n'
            'done\n')
        fake.chmod(0o700)
        send(":let $PATH = $HOME . ':' . g:origpath\r")
        send(F[12], 0.3)
        check('&mouse', '', True)
        send('uno\r')
        send(F[12])
        check("[&buftype, len(term_list()), &mouse]", ['', 2, ''])
        send(' c', 0.3)
        send('dos\r')
        send(b'\x17w')
        check("len(filter(getwininfo(), 'getbufvar(v:val.bufnr, \"mini_codex\", 0)'))", 1)
        check("filter(getwininfo(), 'getbufvar(v:val.bufnr, \"mini_codex\", 0)')[0].width == &columns", int(cols < 120))
        send(F[12])
        check("len(term_list())", 2)
        send(':Codex\r', 0.25)
        send(F[11])
        send('/quit\r', 0.3)
        check("[len(term_list()), exists('t:mini_zoom'), &buftype]", [1, 0, ''])
        starts = (home / 'start.log').read_text().splitlines()
        assert len(starts) == 1 and starts[0].split(' ', 1)[1] == str(project), starts
        job = starts[0].split()[0]
        assert (home/'input.log').read_text().splitlines() == [job+' uno',job+' dos']
        print('OK · Codex conserva el proceso y la raíz del proyecto')
        # Mayús+F12 abre el selector sin enviar texto al chat actual.
        send(F[12], 0.25)
        send('borrador')
        check_zoom(True)
        send(F[10])
        send('\r')  # Cancelar por defecto sin enviar nada a Codex.
        send(SHIFT_F12_ALT, 0.3)
        check("[get(b:, 'mini_resume', 0), len(term_list()), &mouse]", [1, 3, ''], True)
        send('selector\r')
        send(SHIFT_F12)
        check('&buftype', '')
        send(SHIFT_F12_ALT, 0.25)
        check("get(b:, 'mini_resume', 0)", 1, True)
        send(SHIFT_F12_ALT)
        check('&buftype', '')
        send(' r', 0.25)
        send('retomado\r')
        send(F[12], 0.25)
        send(' intacto\r')
        send('/quit\r', 0.35)
        check('len(term_list())', 2)
        send(':CodexResume\r', 0.25)
        send('/quit\r', 0.35)
        check('len(term_list())', 1)
        starts = (home / 'start.log').read_text().splitlines()
        assert len(starts) == 3 and all(s.endswith(' ' + str(project)) for s in starts)
        chat, picker = [s.split()[0] for s in starts[-2:]]
        assert (home/'args.log').read_text().splitlines() == ['0:', '0:', f'3:{RESUME}']
        assert (home/'input.log').read_text().splitlines()[-3:] == [
            picker+' selector', picker+' retomado', chat+' borrador intacto']
        print('OK · Mayús+F12, Espacio r y :CodexResume conservan ambos procesos')
        send(F[4], 0.3)
        send('echo "$var" > terminal.txt\r', 0.3)
        assert (project/'terminal.txt').read_text() == 'ok\n', bytes(trace[-500:])
        send('exit\r', 0.3)
        check('&buftype', '')
        trace.clear()
        send(F[5], 0.65)
        assert b'voz prueba.py' in trace[-3500:], bytes(trace[-600:])
        send('q', 0.35)
        check('&buftype', '')
        # Cambiar el tamaño real del pseudoterminal envía SIGWINCH a Vim.
        def resize(cols, rows):
            fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', rows, cols, 0, 0))
            send('', 0.3)

        def layout(name, windows, terminal=False):
            check("[split(execute('Modo'))[0], winnr('$')]", [name, windows], terminal)

        send(':edit guía.md\r')
        send('GoBORRADOR\x1b', 0.2)
        resize(79, 32)
        layout('auto/compacto', 1)
        send(F[2])
        check("[&ft, winnr('$')]", ['netrw', 1])
        send(F[2])
        check("[getline('$'), &modified]", ['BORRADOR', 1])
        send(F[9])
        check("[getline(1) =~ 'miniVim', winnr('$')]", [1, 1])
        send('q')
        send(F[8]+b'hola\r', 0.3)
        check("[&ft, winnr('$')]", ['qf', 1])
        send('q')
        check("[getline('$'), &modified]", ['BORRADOR', 1])
        send(F[6])
        check("winnr('$')", 1)
        send(':tabclose\r')
        resize(80, 20)
        layout('auto/intermedio', 1)
        send(F[6])
        send(F[7])
        layout('auto/intermedio', 2)
        send(F[2])
        layout('auto/intermedio', 2)
        send(F[2])
        send(' m')
        layout('compacto', 1)
        resize(152, 40)
        layout('compacto', 1)
        send(' m')
        layout('intermedio', 1)
        send(' m')
        layout('completo', 2)
        send(' m')
        layout('auto/completo', 2)
        send(' 1')
        layout('compacto', 1)
        send(' 2')
        layout('intermedio', 1)
        send(' 3')
        layout('completo', 2)
        send(' a')
        resize(110, 29)
        layout('auto/intermedio', 2)
        resize(110, 30)
        layout('auto/completo', 2)
        send(':Modo intermedio\r')
        resize(120, 18)
        layout('intermedio', 2)
        send(' a')
        layout('auto/compacto', 1)
        send(F[4], 0.3)
        send("var=rotacion\r")
        layout('auto/compacto', 1, True)
        resize(96, 25)
        layout('auto/intermedio', 2, True)
        resize(145, 38)
        layout('auto/completo', 3, True)
        send(F[12], 0.3)
        send('primero\r')
        layout('auto/completo', 4, True)
        resize(60, 16)
        layout('auto/compacto', 1, True)
        send(F[4], 0.25)
        send('echo "$var" > intercambio.txt\r')
        assert (project/'intercambio.txt').read_text() == 'rotacion\n'
        send(F[12], 0.25)
        send('segundo\r')
        send(F[12])
        check("[getline('$'), &modified, len(term_list())]", ['BORRADOR', 1, 2])
        send(F[4], 0.3)
        send('echo "$var" > rotacion.txt\r', 0.2)
        assert (project/'rotacion.txt').read_text() == 'rotacion\n'
        send('exit\r', 0.35)
        check("[getline('$'), &modified, len(term_list())]", ['BORRADOR', 1, 1])
        send(' c', 0.3)
        send('tercero\r')
        send('/quit\r', 0.35)
        check("[getline('$'), &modified, len(term_list())]", ['BORRADOR', 1, 0])
        last = (home/'input.log').read_text().splitlines()[-3:]
        assert len({line.split()[0] for line in last}) == 1, last
        assert [line.split()[1] for line in last] == ['primero', 'segundo', 'tercero']
        # Desde el móvil, salir del modo terminal con Ctrl+W N antes de Espacio r.
        resize(80, 41)
        send(' r', 0.25)
        check("[get(b:, 'mini_resume', 0), winnr('$')]", [1, 2], True)
        send(b'\x17z')
        resize(65, 34)
        check("[winnr('$'), winwidth(0), exists('t:mini_zoom')]", [1, 65, 1], True)
        send(b'\x17z')
        check("[winnr('$'), get(b:, 'mini_resume', 0), exists('t:mini_zoom')]", [1, 1, 0], True)
        send(b'\x17N')
        send(' r', 0.25)
        check("[getline('$'), &modified, winnr('$')]", ['BORRADOR', 1, 1])
        send(b'i' + SHIFT_F12_ALT, 0.3)
        check("[get(b:, 'mini_resume', 0), winnr('$')]", [1, 1], True)
        send('/quit\r', 0.35)
        check("[getline('$'), &modified, len(term_list())]", ['BORRADOR', 1, 0])
        assert (home/'args.log').read_text().splitlines() == [
            '0:', '0:', f'3:{RESUME}', '0:', f'3:{RESUME}']
        # Desde los dos paneles de Codex, F2 no se envía al proceso.
        send(':let $MINIVIM_CODEX_NO_DAEMON = "1"\r')
        for key in (F[12], SHIFT_F12):
            send(key, 0.3)
            check('&mouse', '', True)
            send('texto')
            send(F[2], 0.25)
            check("[&ft, len(term_list()), &mouse]", ['netrw', 1, ''])
            send(F[2])
            send(key, 0.25)
            send(' pendiente\r')
            send('/quit\r', 0.35)
            check('&mouse', '')
            check("[getline('$'), &modified, len(term_list())]", ['BORRADOR', 1, 0])
            assert (home/'input.log').read_text().splitlines()[-1].endswith(' texto pendiente')
        assert (home/'args.log').read_text().splitlines()[-2:] == [
            '1:--no-daemon', f'4:--no-daemon {RESUME}']
        assert (project / 'guía.md').read_text() == 'hola\n'
        send(':write\r')
        send(F[2])
        send('/voz\r\r', 0.3)
        check("[expand('%:t'), winnr('$')]", ['voz prueba.py', 1])
        send(F[8]+b'hola\r', 0.3)
        send('\r')
        check("[&buftype, winnr('$')]", ['', 1])
        resize(122, 34)
        layout('auto/completo', 2)
        # Salir desde una terminal con cambios ocultos, incluidos los de [Sin nombre].
        resize(65, 34)
        send(':edit guía.md\r')
        send('GoFINAL\x1b', 0.2)
        send(':enew\r')
        send('inotas\x1b', 0.2)
        send(' q')
        send('c')
        check("[getline(1), &modified]", ['notas', 1])
        send(F[4], 0.3)
        trace.clear()
        send(F[10])
        assert b'Documentos sin guardar: 2' in trace and b'terminales activas (1)' in trace, bytes(trace[-600:])
        send('\r')
        check("get(b:, 'mini_shell', 0)", 1, True)
        send(F[10])
        send('g')
        send('\r')  # No dar nombre al borrador cancela la salida.
        check("[getline(1), &modified, len(term_list())]", ['notas', 1, 1])
        send(' q')
        send('g')
        send('mis notas.txt\r', 0.4)
        # El pseudoterminal puede llegar a EOF antes de que waitpid vea la salida.
        for _ in range(100):
            child, status = os.waitpid(pid, os.WNOHANG)
            if child:
                pid = None
                assert status == 0, (status, bytes(trace[-600:]))
                break
            time.sleep(0.02)
        assert pid is None, bytes(trace[-600:])
        assert (project/'mis notas.txt').read_text() == 'notas\n'
        assert (project/'guía.md').read_text().endswith('FINAL\n')
        print('OK · F10 y Espacio q cancelan o guardan antes de cerrar las terminales')
    finally:
        if pid:
            try:
                os.kill(pid, signal.SIGTERM)
                os.waitpid(pid, 0)
            except ProcessLookupError:
                pass
        os.close(fd)
    print('OK · Fin de la prueba')
