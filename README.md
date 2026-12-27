# miniVim · 0.3.0

Un entorno de edición para terminal pensado para los Dell con Ubuntu de 4 y 8 GB. Reúne el árbol de archivos de Vim, búsquedas con ripgrep, Git con Tig y una terminal que se puede ocultar sin cerrar el proceso. Funciona con teclado y ratón.

## Primer arranque

Requiere Bash, Vim 8.2 o posterior con terminal y netrw, Git, Tig y ripgrep. Usa una terminal UTF-8. En Ubuntu puedes instalar las dependencias con APT.

```bash
sudo apt update
sudo apt install vim git tig ripgrep
git clone git@github.com:Piraito/miniVim.git
cd miniVim
bash minivim --check
bash minivim .
```

El ejemplo presupone acceso por SSH a este repositorio privado. Si usas HTTPS, clona desde `https://github.com/Piraito/miniVim.git` con las credenciales de GitHub que tengas configuradas.

Prueba primero en el propio repositorio. Pulsa **F3**, escribe `README` y confirma con Intro. Pulsa **F6** y busca `mini.vim` con **F3** para comparar ambos archivos. Abre la consola con **F4**, ejecuta `git status` y sal del shell con `exit`. Pulsa **F5** y después `q` para volver desde Tig. Pulsa `Esc`, escribe `:qa` y pulsa Intro para cerrar Vim. Vim avisa si hay cambios sin guardar.

## Instalación opcional para el usuario

```bash
bash instalar.sh
~/.local/bin/minivim .
```

El instalador copia el programa en `~/.local/share/minivim` y crea el enlace `~/.local/bin/minivim`. Se detiene si existe cualquiera de esos destinos. No lo ejecutes con sudo. Si `~/.local/bin` ya está en PATH, usa `minivim .` desde el proyecto que quieras abrir. Para usarlo durante la sesión actual puedes ejecutar `export PATH="$HOME/.local/bin:$PATH"`.

Puedes omitir la instalación y usar `bash /ruta/al/clon/minivim .`. Así, tras un `git pull --ff-only`, la siguiente ejecución usa el código actualizado. La copia instalada es independiente del clon.

### Proyecto y entorno Python

La carpeta que pases a miniVim es la raíz de la terminal y las búsquedas. Si le pasas archivos, abre pestañas y toma como raíz el directorio desde donde lo ejecutas. Ejemplos desde un repositorio local:

```bash
minivim .
minivim README.md mini.vim
```

En PaisajeSonoro, abre la carpeta del proyecto y activa su entorno con `source .venv/bin/activate` dentro de F4 si ya existe. También puedes activarlo antes de lanzar el editor. Los proyectos nunca activan scripts de Python de forma automática. Ocultar la terminal mantiene el proceso mientras miniVim siga abierto. Termina las tareas y escribe `exit` antes de cerrar el editor.

## Modos de visualización

miniVim arranca en **automático** y responde al cambio de tamaño de la terminal. Cuenta columnas y filas de texto. Al girar el móvil o cambiar el tamaño de letra, la terminal debe comunicar las nuevas dimensiones a Vim. Con SSH y tmux importan las dimensiones que recibe la sesión remota.

| Modo | Selección automática | Distribución |
| --- | --- | --- |
| Compacto | Menos de 80 columnas o menos de 20 filas | Un panel ocupa toda la pantalla. F2, F4 y F12 alternan entre el editor y la herramienta. F6 y F7 duplican la vista en otra pestaña. |
| Intermedio | Al menos 80 × 20, sin llegar a completo | Un editor y un segundo panel a petición. F6 y F7 permiten dos editores. Si ya hay dos, cambian el foco. El árbol, la ayuda, la lista de resultados, la consola o Codex pueden ocupar el segundo panel. |
| Completo | Al menos 110 columnas y 30 filas | Árbol al entrar en el modo, varios editores y paneles de terminal y Codex simultáneos. |

### Elegir el modo

En modo normal pulsa Espacio, suéltalo y pulsa la segunda tecla. Con **Espacio m** recorres automático, compacto, intermedio y completo. Con **Espacio a** vuelves directamente a automático.

| Atajo | Comando | Resultado |
| --- | --- | --- |
| Espacio 1 | `:Modo compacto` | Fija un panel. |
| Espacio 2 | `:Modo intermedio` | Fija hasta dos paneles. |
| Espacio 3 | `:Modo completo` | Permite varias divisiones. |
| Espacio a | `:Modo auto` | Vuelve a calcular el modo según las dimensiones actuales. |

La barra superior indica el modo. El prefijo `auto/` señala la detección automática. En pantallas muy estrechas se abrevia, por ejemplo, `A/C` para automático compacto. Para ver el nombre completo y las dimensiones, escribe `:Modo` y pulsa Intro. Una selección manual afecta a toda la sesión y se mantiene hasta que elijas otro modo o cierres miniVim. Cada pestaña se adapta al volver a ella.

Al reducir la pantalla se prioriza el panel activo. Las vistas sobrantes se ocultan y los archivos con cambios siguen en memoria. Usa `:ls` y `:b N` para recuperar un archivo. F4 y F12 recuperan sus procesos mientras sigan activos. Al ampliar se vuelve a disponer de espacio para dividir, sin reconstruir exactamente todas las divisiones anteriores. Los límites de paneles se aplican a los atajos de miniVim. Los comandos nativos de Vim siguen disponibles.

Para el móvil en horizontal con teclado, prueba primero `:Modo`. Con 120 × 18 se elige compacto por la altura. Para comparar dos archivos, pulsa **Espacio 2**, **F6** y **F3**. Vuelve a automático con **Espacio a**.

## Panel opcional de Codex CLI

Desde un proyecto de confianza pulsa **F12**, o bien **Espacio** y después **c** en modo normal. También puedes ejecutar `:Codex`. En compacto ocupa la pantalla. En intermedio se abre a la derecha desde 100 columnas y en completo desde 120. Por debajo de esos umbrales aparece abajo.

- F12 oculta y recupera el mismo proceso durante la sesión de miniVim. El trabajo sigue en marcha al ocultar el panel. Para terminar Codex usa `/quit` en la interfaz de la CLI.
- Usa Ctrl+W y después w para cambiar el foco sin cerrar el panel. F4 conserva su propio shell. Lo que exportes en F4 no cambia el entorno del proceso de Codex.
- Guarda los archivos que quieras que lea Codex. El panel ejecuta `codex` en la raíz del proyecto y respeta los permisos y la configuración de la CLI. No envía automáticamente tu selección ni el contenido sin guardar. Al ocultarlo se comprueban los cambios en disco. Puedes usar `:checktime` en cualquier momento y F5 para revisar el diff.
- Si el binario no está en PATH el resto de miniVim sigue funcionando. La [guía de Codex CLI](https://developers.openai.com/codex/cli/) explica la instalación. Antes de abrir el editor comprueba `codex --version` e inicia sesión con `codex login`. Si el Dell no tiene navegador, puedes probar `codex login --device-auth` y completar el acceso desde otro dispositivo.
- Si la CLI se cierra al arrancar, ejecuta `codex` en F4 para leer el diagnóstico. Comprueba en cada Dell el funcionamiento del binario para su CPU y sistema operativo.

## Teclado

Pulsa `i` para escribir y `Esc` para volver al modo normal. Los comandos que empiezan por dos puntos se confirman con Intro. Para los atajos con Espacio, pulsa la barra y suéltala antes de la letra.

| Tecla | Acción |
| --- | --- |
| Espacio m / Espacio a | Recorrer los modos / volver a automático. |
| F2 o Espacio b | Mostrar u ocultar el árbol. Al iniciar en completo aparece a la izquierda. |
| F3, Ctrl+P o Espacio p | Buscar parte del nombre o de la ruta. |
| F4 | Abrir u ocultar la consola del proyecto. |
| F5 o Espacio g | Abrir Tig en la vista de estado del repositorio. |
| F6 / F7 | Dividir en columnas / filas o abrir otra pestaña en compacto. |
| F8 o Espacio f | Buscar texto literal en el proyecto sin distinguir mayúsculas. |
| F12 o Espacio c | Mostrar u ocultar Codex CLI. |
| F9 o Espacio h | Mostrar la ayuda rápida. Pulsa q para cerrarla. |
| Ctrl+W y luego w | Pasar al panel siguiente, también desde la consola. |
| Espacio t | Crear pestaña. Usa gt y gT para avanzar y retroceder. |
| Espacio s o :w | Guardar el archivo actual. Para uno nuevo usa :w nombre.py. |
| :ls, :bn, :bp | Listar y recorrer los archivos abiertos. |
| :Recordar / :Reabrir | Guardar la lista de archivos en disco y recuperar esos archivos en pestañas. |
| :q / :qa | Cerrar el panel actual / salir de todo el editor. |

- En el árbol, Intro abre, `%` crea un archivo, `d` crea una carpeta, `R` renombra y `t` abre en una pestaña. Con el ratón puedes cambiar de panel. Para seleccionar texto con la propia terminal suele servir mantener pulsada Mayús.
- En la lista de resultados, Intro abre la coincidencia y `q` cierra la lista cuando tiene el foco. Si hay un único resultado, se abre directamente. Las búsquedas respetan las exclusiones habituales de ripgrep, incluyen archivos ocultos y omiten .git, .venv, node_modules y __pycache__. Se muestran hasta 300 resultados.
- En la vista de estado de Tig, selecciona un archivo, pulsa Intro para ver diferencias, `u` para preparar o retirar cambios, `C` mayúscula para iniciar un commit y `q` para volver. El editor del mensaje depende de tu configuración de Git. Para otras operaciones puedes usar Git en F4.
- Se conserva la edición modal de Vim. El autocompletado básico de palabras se activa con Ctrl+N o Ctrl+P al escribir. No hay servidor de lenguaje ni indexación permanente.
- Los atajos de función funcionan en modo normal y de inserción. Dentro del shell usa F4 para volver al editor. Algunos escritorios o emuladores reservan ciertas teclas.

## Archivos propios y retirada

Se usa un perfil independiente con el runtime de Vim, sin cargar el vimrc personal, los complementos del usuario ni viminfo. El estado se guarda en `~/.local/state/minivim`. Incluye los archivos de recuperación y, bajo petición, una lista JSON por proyecto con nombres y líneas. No se guarda el contenido sin escribir en disco, el diseño de paneles ni los procesos. Las listas contienen rutas locales.

Para retirar la instalación, cierra miniVim y comprueba que el enlace apunta a tu copia antes de quitarla. Estos comandos conservan los datos de recuperación.

```bash
dest="$HOME/.local/share/minivim"
bin="$HOME/.local/bin/minivim"
if [ "$(readlink "$bin")" = "$dest/minivim" ]; then
    rm -- "$bin" "$dest/minivim" "$dest/mini.vim" "$dest/README.md"
    rmdir -- "$dest"
fi
```

Para actualizar desde 0.1.0 o 0.2.0, cierra miniVim y ejecuta `git pull --ff-only` y `bash instalar.sh --actualizar` en el clon. El instalador comprueba que la copia instalada se conserva intacta antes de reemplazarla.

## Pruebas

Ejecuta `python3 tests/smoke.py` desde el clon con Python 3.8 o posterior. Solo usa la biblioteca estándar. Crea un HOME temporal, instala el programa allí y emula una terminal con un repositorio de prueba. Verifica el árbol, las búsquedas, la edición, las divisiones, la ayuda, la lista de archivos, la persistencia del shell y la apertura y salida de Tig. Una CLI simulada verifica que Codex conserva el proceso y se inicia en el directorio correcto. La prueba redimensiona el pseudoterminal, cambia el modo manualmente y comprueba que se mantienen las ediciones pendientes y las sesiones de F4 y F12. Para probar el panel lateral usa `MINIVIM_TEST_COLS=150 python3 tests/smoke.py`. No crea commits ni necesita red.

Probado en Linux con Vim 8.2.2434 y 9.1.1230, Tig 2.5.8 y ripgrep 15.2.0. Queda por comprobar el rendimiento en los dos Dell. El HP de 32 bits queda para una fase posterior.
