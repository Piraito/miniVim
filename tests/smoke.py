"""Prueba en un pseudoterminal con un HOME y un repositorio efímeros."""
import json
import os
from pathlib import Path
import pty
import select
import subprocess
import tempfile
import termios
import time
import signal

BASE = Path(__file__).resolve().parents[1]
F = {2:b'\x1bOQ', 3:b'\x1bOR', 4:b'\x1bOS', 5:b'\x1b[15~', 6:b'\x1b[17~',
     7:b'\x1b[18~', 8:b'\x1b[19~', 9:b'\x1b[20~', 12:b'\x1b[24~'}


def send(keys, delay=0.11):
    if keys:
        os.write(fd, keys if isinstance(keys, bytes) else keys.encode('utf-8'))
    end = time.monotonic() + delay
    while time.monotonic() < end and select.select([fd], [], [], max(0, end-time.monotonic()))[0]:
        try:
            trace.extend(os.read(fd, 65536))
        except OSError:
            break


def check(expr, expected):
    result = home / 'result'
    result.unlink(missing_ok=True)
    send(":call writefile([json_encode(" + expr + ")], $HOME.'/result')\r")
    for _ in range(50):
        if result.exists() and result.stat().st_size:
            break
        send('', 0.06)
    assert result.exists(), (expr, bytes(trace[-600:]))
    actual = json.loads(result.read_text())
    assert actual == expected, (expr, actual, expected, bytes(trace[-600:]))
    print('OK', expr, flush=True)


with tempfile.TemporaryDirectory() as tmp:
    home = Path(tmp)
    project = home / 'Proyecto de audio'
    project.mkdir()
    os.environ.update(HOME=tmp, TERM='xterm-256color', SHELL='/bin/bash', LANG='C.UTF-8',
                      GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null')
    (home / '.vimrc').write_text('let g:external_rc = 1\n')
    (project / 'voz prueba.py').write_text('print("hola")\n')
    (project / 'guía.md').write_text('hola\n')
    (project / '.venv').mkdir()
    (project / '.venv' / 'oculto.py').write_text('hola\n')
    subprocess.run(['git', 'init', '-q', str(project)], check=True)
    subprocess.run(['bash', str(BASE/'instalar.sh')], check=True)
    exe = home / '.local/bin/minivim'
    trace = bytearray()
    cols = int(os.getenv('MINIVIM_TEST_COLS', '112'))
    pid, fd = pty.fork()
    if pid == 0:
        import fcntl
        import struct
        fcntl.ioctl(0, termios.TIOCSWINSZ, struct.pack('HHHH', 34, cols, 0, 0))
        os.execv(str(exe), [str(exe), str(project)])
    try:
        send('', 0.8)
        check("[winnr('$'), &ft, exists('g:external_rc')]", [2,'',0])
        send(F[2])
        check("winnr('$')", 1)
        send(F[2])
        check("winnr('$')", 2)
        send(':1wincmd w\r')
        check('&ft', 'netrw')
        send('/guía\r\r', 0.3)
        check("expand('%:t')", 'guía.md')
        send(F[3] + b'voz\r', 0.25)
        check("[expand('%:t'), &ft]", ['voz prueba.py','python'])
        send('Go# nueva línea\x1b', 0.2)
        send(' s')
        check('&modified', 0)
        assert 'nueva línea' in (project / 'voz prueba.py').read_text()
        send(F[6])
        check("winnr('$')", 3)
        send(F[7])
        check("winnr('$')", 4)
        send(':close\r:close\r')
        send(F[8]+b'hola\r', 0.25)
        check("[&ft, len(getqflist())]", ['qf',2])
        send('q')
        send(F[9])
        check("getline(1) =~ 'miniVim'", 1)
        send('q')
        send(':Recordar\r:Reabrir\r')
        check("tabpagenr('$') >= 2", 1)
        send(F[4], 0.3)
        send("var=ok\r")
        send(F[4])
        check('&buftype', '')
        # Se prueba el panel sin conectar a un servicio ni usar credenciales.
        send(":let g:origpath = $PATH | let $PATH = $HOME\r")
        send(F[12])
        check("len(term_list())", 1)
        fake = home / 'codex'
        fake.write_text(
            '#!/bin/sh\n'
            'echo "$$ $PWD" >> "$HOME/start.log"\n'
            'while read -r line; do\n'
            '  [ "$line" = /quit ] && exit 0\n'
            '  echo "$$ $line" >> "$HOME/input.log"\n'
            'done\n')
        fake.chmod(0o700)
        send(":let $PATH = $HOME . ':' . g:origpath\r")
        send(F[12], 0.3)
        send('uno\r')
        send(F[12])
        check("[&buftype, len(term_list())]", ['', 2])
        send(' c', 0.3)
        send('dos\r')
        send(b'\x17w')
        check("len(filter(getwininfo(), 'getbufvar(v:val.bufnr, \"mini_codex\", 0)'))", 1)
        check("filter(getwininfo(), 'getbufvar(v:val.bufnr, \"mini_codex\", 0)')[0].width == &columns", int(cols < 120))
        send(F[12])
        check("len(term_list())", 2)
        send(':Codex\r', 0.25)
        send('/quit\r', 0.3)
        check("len(term_list())", 1)
        starts = (home / 'start.log').read_text().splitlines()
        assert len(starts) == 1 and starts[0].split(' ', 1)[1] == str(project), starts
        job = starts[0].split()[0]
        assert (home/'input.log').read_text().splitlines() == [job+' uno',job+' dos']
        print('OK · Codex conserva el proceso y la raíz del proyecto')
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
        send(':qa\r', 0.4)
        assert os.waitpid(pid, os.WNOHANG) == (pid,0)
        pid = None
    finally:
        if pid:
            try:
                os.kill(pid, signal.SIGTERM)
                os.waitpid(pid, 0)
            except ProcessLookupError:
                pass
        os.close(fd)
    print('OK · Fin de la prueba')
