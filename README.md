# miniVim

**Un entorno de programación para la terminal basado en Vim.** Abre un proyecto, busca archivos con ripgrep, revisa cambios de Git con Tig y ejecuta comandos sin salir del editor. La distribución se adapta al espacio disponible, desde una sesión SSH en el móvil hasta una terminal de escritorio.

miniVim usa los componentes incluidos con Vim y mantiene su configuración separada de tu `~/.vimrc`. Puedes probarlo directamente desde el repositorio. El panel de Codex CLI es opcional.

## Inicio rápido

Necesitas Linux, Bash, una terminal UTF-8, Vim 8.2 o posterior con soporte de terminal y netrw, Git, Tig y ripgrep. En Debian o Ubuntu puedes instalar las dependencias con APT.

```bash
sudo apt update
sudo apt install vim git tig ripgrep
```

Clona el repositorio, comprueba las dependencias y abre el proyecto.

```bash
git clone https://github.com/Piraito/miniVim.git
cd miniVim
bash minivim --check
bash minivim .
```

### Primera sesión

1. Pulsa **F3**, escribe `README.md` y confirma con Intro para abrir este archivo.
2. Pulsa **F6** y busca `mini.vim` con **F3**. En modo compacto se abrirá en otra pestaña. En una terminal más amplia podrás ver ambos archivos en paralelo.
3. Abre la consola con **F4** y ejecuta `git status`. Vuelve a pulsar **F4** para ocultarla y recuperarla. Escribe `exit` para terminar el proceso.
4. Abre **F5** para explorar los cambios con Tig. Pulsa `q` para volver.
5. Pulsa **F9** para consultar los atajos y **F10** para salir de miniVim. En el móvil puedes pulsar **Espacio** y después **q** en modo normal.

## Instalación por usuario

Si prefieres tener el comando disponible desde cualquier proyecto, ejecuta el instalador desde el clon con tu usuario habitual, sin `sudo`.

```bash
bash instalar.sh
~/.local/bin/minivim .
```

El instalador copia miniVim, el README y la licencia en `~/.local/share/minivim` y crea el enlace `~/.local/bin/minivim`. Se detiene si alguno de los dos destinos ya existe. Si hace falta, añade el directorio al `PATH` de la sesión actual.

```bash
export PATH="$HOME/.local/bin:$PATH"
```

### Abrir un proyecto

Escribe `minivim` para trabajar en la carpeta actual. También puedes indicar otra carpeta como raíz de las búsquedas y directorio inicial de la consola. Si indicas varios archivos, se abren en pestañas.

```bash
minivim
minivim ~/proyectos
minivim README.md mini.vim
```

Si tu proyecto de Python ya tiene un entorno virtual, puedes activarlo desde **F4** con `source .venv/bin/activate`. Al ocultar la consola se mantiene la sesión. Si quieres que los demás procesos hereden ese entorno, actívalo antes de iniciar miniVim.

## Modos de visualización

miniVim arranca en modo automático. La barra superior indica el modo activo y el comando `:Modo` muestra las dimensiones que recibe Vim en columnas y filas.

| Modo | Selección automática | Distribución |
| --- | --- | --- |
| Compacto | Menos de 80 columnas o menos de 20 filas | Un panel a pantalla completa. F6 y F7 abren otra pestaña. |
| Intermedio | Desde 80 × 20, sin alcanzar 110 × 30 | Dos editores o un editor y una herramienta. Con dos editores abiertos, F6 y F7 cambian el foco. |
| Completo | Al menos 110 columnas y 30 filas | Árbol lateral, varios editores y paneles independientes para la consola y Codex. |

En modo normal, pulsa y suelta la barra espaciadora antes de la segunda tecla.

| Atajo | Comando | Acción |
| --- | --- | --- |
| Espacio m | | Recorrer los modos. |
| Espacio 1 | `:Modo compacto` | Fijar un panel. |
| Espacio 2 | `:Modo intermedio` | Usar hasta dos paneles. |
| Espacio 3 | `:Modo completo` | Permitir varias divisiones. |
| Espacio a | `:Modo auto` | Volver a la detección automática. |

Una selección manual se mantiene durante la sesión, aunque cambie el tamaño de la terminal. En automático, al reducir el espacio, miniVim conserva el panel activo y oculta las vistas sobrantes. Los archivos con cambios siguen en memoria. Usa `:ls` y `:b N` para recuperar un archivo. Al ampliar la terminal puedes volver a dividir el editor. La distribución anterior no se reconstruye exactamente.

En una sesión SSH o tmux, miniVim utiliza el tamaño que recibe la terminal remota. Por ejemplo, con 120 × 18 se activa el modo compacto por la altura. Para comparar dos archivos, pulsa **Espacio 2**, **F6** y **F3**. Vuelve al modo automático con **Espacio a**.

## Atajos

Pulsa `i` para escribir y `Esc` para volver al modo normal. Confirma los comandos de Vim con Intro.

| Tecla | Acción |
| --- | --- |
| F2 o Espacio b | Mostrar u ocultar el árbol de archivos. |
| F3, Ctrl+P o Espacio p | Buscar parte del nombre o de la ruta. |
| F4 | Abrir u ocultar la consola del proyecto. |
| F5 o Espacio g | Alternar entre la pestaña de Tig y el panel de origen. |
| F6 / F7 | Dividir en columnas o filas. En compacto se abre otra pestaña. |
| F8 o Espacio f | Buscar texto literal sin distinguir mayúsculas. |
| Esc Esc | En modo normal, pulsa Esc dos veces para quitar el resaltado de la búsqueda de Vim. Puedes repetirla con `n` o `N`. |
| F9 o Espacio h | Mostrar la ayuda rápida. Pulsa `q` o F9 para cerrarla. |
| F10 o Espacio q | Salir de miniVim, incluidas todas las pestañas y terminales integradas. |
| Ctrl+W z | Maximizar el panel activo o recuperar la distribución anterior. |
| F12 o Espacio c | Abrir u ocultar Codex CLI. |
| Mayús+F12 o Espacio r | Retomar una conversación de Codex. |
| Ctrl+W y luego w | Pasar al panel siguiente, también desde la consola. |
| Espacio y | Alternar entre la selección del terminal local y el control del ratón por Vim. |
| Espacio t | Crear una pestaña. Usa `gt` y `gT` para avanzar y retroceder. |
| Espacio s o `:w` | Guardar el archivo. Para uno nuevo usa `:w nombre.py`. |
| `:ls`, `:bn`, `:bp` | Listar y recorrer los archivos abiertos. |
| `:Recordar` / `:Reabrir` | Guardar la lista de archivos del proyecto o recuperarlos en pestañas. |
| `:q` / `:qa` | Cerrar el panel actual o salir del editor. |

- **Árbol de archivos.** Intro abre, `%` crea un archivo, `d` crea una carpeta, `R` renombra y `t` abre en una pestaña. El clic derecho ya no activa el borrado. Para borrar deliberadamente, usa `D` y revisa la confirmación.
- **Búsqueda.** Intro abre una coincidencia y `q` cierra la lista. Un resultado único se abre directamente. Las búsquedas respetan las exclusiones habituales de ripgrep, incluyen archivos ocultos y omiten `.git`, `.venv`, `node_modules` y `__pycache__`. Se muestran hasta 300 resultados.
- **Git.** En la vista de estado de Tig, selecciona un archivo y pulsa Intro para ver las diferencias. Usa `u` para preparar o retirar cambios, `C` mayúscula para iniciar un commit y `q` para volver.
- **Edición.** En modo de inserción, Ctrl+N o Ctrl+P completan palabras. Los atajos con Espacio se usan en modo normal. Algunos emuladores de terminal reservan teclas de función.

### Salir de miniVim

Pulsa **F10** desde el editor, la consola, Codex o Tig. También puedes usar **Espacio q** en modo normal. Si hay una búsqueda esperando texto, cancélala primero con **Esc**.

Si todo está guardado y las terminales están cerradas, sales directamente. En los demás casos, miniVim avisa de los documentos pendientes y las terminales que se cerrarán, incluso las ocultas.

- **Intro** o **C** cancela la salida.
- Con cambios pendientes, **G** guarda todo y sale. Para cada documento sin nombre, escribe la ruta o pulsa Intro sin escribir nada para cancelar. **D** descarta los cambios y sale.
- Si solo quedan terminales activas, **S** confirma la salida.

Al salir se cierran los procesos integrados. Si prefieres dejarlos en marcha en tmux, pulsa **Ctrl+B** y después **d** para desconectarte.

### Cambiar de panel sin usar el ratón

Las teclas de **F2 a F12** y **Mayús+F12** funcionan también mientras escribes en Bash, Codex o Tig. miniVim recibe esas teclas antes que el programa del panel. Los atajos con Espacio siguen reservados para el modo normal de Vim.

Pulsa **F2** desde la consola para mostrar u ocultar el árbol. Si estabas escribiendo un comando, se conserva la línea sin ejecutarla.

- En modo completo, **Ctrl+W** y después **j** baja a la consola si la tienes debajo. Usa **h**, **j**, **k** y **l** después de **Ctrl+W** para moverte a la izquierda, abajo, arriba y a la derecha.
- En compacto e intermedio, el árbol sustituye a la consola. Pulsa **F4** para recuperarla. Si estabas en Codex, vuelve con **F12** o **Mayús+F12** según el panel.
- Desde Tig, **F5** vuelve al panel de origen y conserva la pestaña de Git. Las demás teclas de función actúan en la pestaña de origen. Pulsa **q** dentro de Tig para terminarlo.

### Maximizar un panel

Pulsa **Ctrl+W**, suelta ambas teclas y pulsa **z**. Repite el mismo atajo para volver. Funciona en el editor, el árbol, la ayuda, la terminal y Codex, incluso mientras escribes. La barra superior indica **ZOOM**. Si el panel ya ocupa toda la pantalla, se queda como está.

También siguen disponibles **F11** y, en modo normal, **Espacio z**. Para cerrar la ventana de vista previa de Vim usa `:pclose`.

El zoom usa una pestaña temporal con el mismo contenido y el mismo proceso. Puedes seguir escribiendo y volver sin perder el borrador. Si la pantalla cambia de tamaño, al volver se aplica el modo de visualización correspondiente.

### Seleccionar y copiar texto

Por defecto, miniVim deja el ratón en manos de tu terminal local en toda la pantalla, incluidos el árbol, la consola de **F4** y Codex. Arrastra para seleccionar texto visible y usa la opción **Copiar** de la aplicación de terminal. En Terminal de macOS pulsa **⌘ C**. En el móvil usa la selección de texto de tu cliente SSH si está disponible.

Para evitar que se mezclen columnas de varios paneles, maximiza el que quieras copiar o haz una selección rectangular. Mantén pulsadas las teclas indicadas mientras arrastras con el botón izquierdo.

| Terminal | Selección rectangular |
|---|---|
| Konsole de KDE | Ctrl + Alt |
| GNOME Terminal | Ctrl |
| Terminal de macOS | Opción (⌥) |

Si quieres usar el ratón para cambiar de panel o mover el cursor, pulsa **Espacio y** en modo normal. El arrastre pasa a Vim. Repite **Espacio y** para volver a la selección local. En el árbol, usa **Intro** para abrir el archivo bajo el cursor. Los atajos de ratón propios de netrw están desactivados en ambos modos.

Para ver líneas anteriores de la consola, pulsa **Ctrl+W** y después **N** mayúscula. Desplázate con **Ctrl+U** y **Ctrl+D** y pulsa **i** para seguir escribiendo. La selección local solo abarca lo que muestra la pantalla. La tecla **y** sigue copiando en Vim.

## Codex CLI opcional

Arranca con `minivim`. El lanzador utiliza primero el ejecutable `codex` del `PATH`. Si falta, busca la versión ejecutable más reciente de Codex para Linux en las extensiones de VS Code Server de tu usuario. La detección se repite en cada arranque, sin modificar tu perfil de shell. Puedes comprobar qué ejecutable se ha elegido con `minivim --check`.

Si necesitas instalar Codex, sigue la [guía de instalación de Codex CLI](https://developers.openai.com/codex/cli/). Comprueba que `codex --version` funciona e inicia sesión con `codex login`. En equipos sin navegador puedes probar `codex login --device-auth`.

Desde un proyecto de confianza pulsa **F12** o ejecuta `:Codex`. El panel ocupa la pantalla en compacto. En intermedio se abre a la derecha a partir de 100 columnas y en completo a partir de 120. Por debajo de esos umbrales aparece abajo.

- **F12** oculta y recupera el mismo proceso. Usa `/quit` dentro de Codex para terminarlo. La consola de **F4** mantiene su propio entorno.
- Guarda los archivos que quieras que lea Codex. miniVim ejecuta `codex` en la raíz del proyecto con la configuración de la CLI. El panel no envía automáticamente tu selección ni el contenido sin guardar.
- Al ocultar el panel se comprueban los cambios en disco. También puedes ejecutar `:checktime` y revisar las diferencias con **F5**.
- Si el panel se cierra al arrancar, ejecuta `codex` en **F4** para leer el diagnóstico.

Con la copia de `~/.vscode-server/extensions/openai.chatgpt-*/bin/linux-*/codex`, miniVim añade automáticamente `--no-daemon` al abrir o retomar un chat. Para ajustar este comportamiento, la variable opcional `MINIVIM_CODEX_NO_DAEMON` admite `0` para desactivarlo y `1` para forzarlo.

### Retomar una conversación

Pulsa **Mayús+F12** o ejecuta `:CodexResume` para abrir el historial de todos los proyectos. En el móvil, desde el editor en modo normal, pulsa **Espacio** y después **r** minúscula. Elige un chat y confirma con Intro.

Al abrir el selector, miniVim ejecuta `codex resume --all --include-non-interactive`. Así se incluyen sesiones de otros directorios y sesiones no interactivas. También puedes retomar conversaciones de VS Code si la extensión y la CLI comparten el historial local.

Si aparece **Working directory · resume**, revisa las rutas que muestra Codex. **Session** es el último directorio de trabajo registrado en la conversación. **Current** es el directorio desde el que se ha lanzado el selector, normalmente la raíz del proyecto abierto en miniVim.

| Opción de Codex | Dónde continuar |
| --- | --- |
| 1. Use session directory | En la carpeta de la conversación, solo esta vez. |
| 2. Use current directory | En la carpeta actual, solo esta vez. |
| 3. Always use session directory | Usar siempre la última carpeta registrada en cada conversación. |
| 4. Always use current directory | Usar siempre la carpeta desde la que se retoma la conversación. |

Si alternas entre proyectos y quieres que cada chat siga en su propia carpeta, elige **3**. La elección afecta al directorio de trabajo de Codex. El árbol de miniVim sigue mostrando el proyecto que abriste.

El proceso de **F12** permanece independiente, con su borrador intacto. Cada atajo muestra u oculta su propio proceso. Para elegir otro chat dentro de la sesión retomada, usa `/resume` en Codex. Para cerrarla, usa `/quit`.

Si ya estás escribiendo en la terminal, pulsa **Ctrl+W** y después **N** mayúscula para pasar al modo normal de terminal antes de usar **Espacio r**. Así puedes escribir espacios y letras en el chat sin activar atajos.

miniVim reconoce las secuencias `Esc [24;2~` y `Esc [34~` para **Mayús+F12**. Si tu terminal envía únicamente `Esc` o reserva esa combinación, usa **Espacio r**.

## Actualización

Desde el clon, cierra miniVim y descarga los cambios.

```bash
git pull --ff-only
```

Si ejecutas miniVim directamente desde el clon, la próxima sesión usará la versión actualizada. Si instalaste una copia para tu usuario, actualízala también.

```bash
bash instalar.sh --actualizar
```

El instalador comprueba los archivos de la copia instalada antes de reemplazarlos. Si detecta una modificación local, se detiene para que puedas revisarla.

## Datos locales y desinstalación

miniVim usa un perfil independiente del `vimrc`, los complementos y el historial de Vim del usuario. En `~/.local/state/minivim` se guardan archivos de recuperación y, al ejecutar `:Recordar`, una lista JSON por proyecto con rutas y números de línea. La lista no incluye cambios sin guardar, la distribución de los paneles ni los procesos.

Para retirar la instalación por usuario, cierra miniVim y ejecuta el siguiente bloque. Conserva el clon y los datos de recuperación.

```bash
dest="$HOME/.local/share/minivim"
bin="$HOME/.local/bin/minivim"
if [ "$(readlink "$bin")" = "$dest/minivim" ]; then
    rm -- "$bin" "$dest/minivim" "$dest/mini.vim" "$dest/README.md"
    if [ -f "$dest/LICENSE" ]; then
        rm -- "$dest/LICENSE"
    fi
    rmdir -- "$dest"
fi
```

## Pruebas

Con Python 3.8 o posterior, ejecuta las pruebas desde el clon. Solo requieren la biblioteca estándar de Python y las dependencias de miniVim.

```bash
python3 tests/smoke.py
MINIVIM_TEST_COLS=150 python3 tests/smoke.py
```

La prueba crea un directorio personal y un repositorio temporales. En un pseudoterminal verifica la edición, el árbol, las búsquedas, Git, las divisiones, los cambios de tamaño y la conservación de los procesos y de las ediciones pendientes. Utiliza una CLI simulada para comprobar los atajos de Codex, los argumentos de `resume` y la conservación del borrador de F12. Puedes elegir el tipo de terminal de la prueba con `MINIVIM_TEST_TERM`, por ejemplo `MINIVIM_TEST_TERM=screen python3 tests/smoke.py`. No necesita red ni credenciales.

Probado en Linux con Vim 8.2.2434 y 9.1.1230, Tig 2.5.8 y ripgrep 15.2.0.

## Licencia

[Licencia MIT](LICENSE) · Copyright (c) 2026 Piraito
