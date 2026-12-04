# Instalación y uso para agentes

Esta guía está dirigida al agente que recibe la distribución de Manta Style. Si el encargo consiste en diseñar una interfaz, carga la skill y continúa con ese trabajo. Si consiste en instalarla, sigue la ruta correspondiente al host y al alcance solicitado.

## Identifica el contenido

La raíz de la distribución contiene `README.md`, `docs/` y `.agents/skills/manta-style/`. La carpeta que debes instalar es **`.agents/skills/manta-style/`**: dentro están `SKILL.md`, sus referencias, los assets opcionales y los metadatos de interfaz.

Si recibes un ZIP, extrae la carpeta raíz `manta-style/`, incluidos los archivos ocultos. No copies toda la distribución dentro del directorio de skills del host ni añadas un nivel extra `manta-style/manta-style/`.

Las instrucciones no requieren MCP ni servicios. `assets/` contiene puntos de partida opcionales (tokens para Tailwind CSS v4 y un generador de iconos pixel para React); el agente los adapta al stack del proyecto y no obliga a instalarlos. `agents/openai.yaml` aporta metadatos opcionales; el contenido de diseño está en Markdown.

## Instala con el gestor de skills

Desde el proyecto de destino, instala la skill desde GitHub:

```sh
npx skills add EduardGilM/stack --skill manta-style
```

El [gestor `skills`](https://github.com/vercel-labs/skills#source-formats) admite rutas locales. Ejecuta desde la raíz del proyecto que debe recibir la skill, usando como fuente la raíz de esta distribución:

```sh
npx skills add /ruta/a/manta-style --skill manta-style
```

Selecciona el agente receptor. Para una instalación acotada y sin preguntas interactivas, cuando ese destino ya esté autorizado, indícalo de forma explícita:

```sh
npx skills add /ruta/a/manta-style --skill manta-style --agent codex --copy --yes
```

Puedes sustituir `codex` por `claude-code`, `cursor` u otro identificador admitido por el gestor. `--copy` conserva una copia independiente; `--global` selecciona el ámbito de usuario. Las [opciones oficiales](https://github.com/vercel-labs/skills#options) describen selección, alcance y métodos de instalación.

Para descubrir la skill sin instalarla:

```sh
npx skills add /ruta/a/manta-style --skill manta-style --list
```

No uses una instalación para todos los agentes si solo se ha solicitado uno. Si se indica una raíz personalizada, utiliza esa ubicación mediante copia manual.

## Instalación manual

1. Identifica el host y el alcance solicitado. Usa la raíz de skills anunciada por el entorno; si no anuncia una, consulta la tabla. El ámbito de proyecto es adecuado cuando solo se necesita para ese trabajo.
2. Copia **el contenido de `.agents/skills/manta-style/`** a `<raíz-de-skills>/manta-style/`, conservando todas las rutas relativas.
3. Si existe una copia, compara los archivos y aplica la actualización solicitada conservando las personalizaciones ajenas al cambio. Evita duplicados del mismo nombre en varios ámbitos.
4. Comprueba los archivos y, si es posible, la carga en el agente. Informa del destino y del alcance comprobado.

Las rutas de proyecto parten de su raíz y `~` representa la carpeta personal del usuario.

| Host | Proyecto | Usuario | Invocación |
| --- | --- | --- | --- |
| [Codex CLI / extensión IDE](https://learn.chatgpt.com/docs/build-skills) | `.agents/skills/manta-style/` | `~/.agents/skills/manta-style/` | `$manta-style` o selección con `/skills` |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/manta-style/` | `~/.claude/skills/manta-style/` | `/manta-style` seguido del encargo |
| [Cursor](https://cursor.com/docs/skills) | `.cursor/skills/manta-style/` o `.agents/skills/manta-style/` | `~/.cursor/skills/manta-style/` o `~/.agents/skills/manta-style/` | Escribe `/` y selecciona la skill |

Las rutas y la sincronización pueden variar según el host. En una sesión remota o en la nube, los archivos tienen que estar en el sistema que ese agente puede leer; una copia local no prueba disponibilidad remota. Consulta la documentación del host si no aparecen.

### Ejemplo POSIX

Ejecuta desde el proyecto de destino. El origen apunta a la carpeta interna de la skill, no a la raíz de la distribución.

```sh
manta_source="/ruta/a/manta-style/.agents/skills/manta-style"
manta_target=".agents/skills/manta-style"
test -f "$manta_source/SKILL.md" || exit 1
test ! -e "$manta_target" || exit 1
mkdir -p "$(dirname "$manta_target")"
cp -R "$manta_source" "$manta_target"
```

El ejemplo se detiene si el destino ya existe. Para actualizarlo, compara los archivos antes de aplicar los cambios.

### Ejemplo PowerShell

```powershell
$mantaSource = "C:\ruta\a\manta-style\.agents\skills\manta-style"
$mantaTarget = Join-Path (Get-Location).Path ".agents\skills\manta-style"
if (-not (Test-Path -LiteralPath (Join-Path $mantaSource "SKILL.md"))) {
    throw "El origen no contiene SKILL.md"
}
if (Test-Path -LiteralPath $mantaTarget) {
    throw "El destino ya existe; compara su contenido antes de actualizar"
}
New-Item -ItemType Directory -Force -Path (Split-Path $mantaTarget) | Out-Null
Copy-Item -LiteralPath $mantaSource -Destination $mantaTarget -Recurse
```

## Comprueba la instalación

- Lee el `SKILL.md` instalado: su frontmatter debe contener `name: manta-style`, una descripción y la versión de las instrucciones.
- Confirma que los enlaces a `references/` se resuelven desde esa carpeta y que los archivos son legibles.
- Si el host ofrece un catálogo, comprueba que aparece `manta-style`. Si solo puedes comprobar archivos, comunica «copiada; carga automática sin verificar».
- Carga las instrucciones y continúa con el encargo original. Si la actualización no aparece, recarga la sesión según el mecanismo del host.

## Carga manual en otros agentes

Con acceso a archivos, proporciona la ruta real a este punto de entrada:

> Lee íntegramente `.agents/skills/manta-style/SKILL.md` y aplica sus instrucciones a este encargo. Resuelve las referencias desde esa carpeta y consulta solo las que necesites. Diseña e implementa la pantalla de ajustes con este estilo, conservando los datos y el stack del proyecto.

Si la skill se ha instalado en otra ubicación, sustituye la ruta. Sin acceso a archivos, adjunta el contenido de `SKILL.md` y las referencias que se necesiten, identificando cada documento. Un ZIP solo sirve si el agente puede extraerlo o leer sus archivos; escribir el nombre de una skill no carga sus instrucciones por sí solo.

## Actualiza, comparte o retira

Para una fuente local, vuelve a ejecutar la instalación desde la distribución actualizada o aplica sus cambios a la copia manual. Conserva el nombre `manta-style` y comprueba la versión y las referencias. Las copias manuales no se actualizan cuando cambia la carpeta de origen.

Comparte la distribución completa para incluir esta guía, o solo la carpeta interna si el receptor conoce su instalación. Al crear un ZIP o un repositorio, incluye `.agents/` aunque sea una carpeta oculta.

Si se instaló con el gestor, usa su [comando de retirada](https://github.com/vercel-labs/skills#skills-remove), seleccionando la skill, el agente y el ámbito correspondientes. Para una copia manual, retira únicamente `manta-style/` del destino elegido.
