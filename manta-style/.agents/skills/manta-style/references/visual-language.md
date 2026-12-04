# Tokens y fundamentos

Valores de referencia del estilo. El archivo completo, listo para Tailwind CSS v4, está en [`../assets/theme.css`](../assets/theme.css). Si cambias colores para otra marca, conserva la relación entre capas y la regla de una sola señal.

## Superficies del panel (de atrás adelante)

| Rol | Valor | Uso |
| --- | --- | --- |
| Fondo del shell (`.backdrop`) | `linear-gradient(180deg, #3e3e40, #2a2a2c)` | Se ve en los huecos entre tarjetas y, atenuado, a través de ellas |
| `glass` | `rgb(8 8 9 / .56)` + `backdrop-filter: blur(40px) saturate(1.15)` + `inset 0 1px 0 rgb(255 255 255/.08), inset 0 0 0 1px rgb(255 255 255/.035)` | Rail, panel lateral, panel principal |
| `pane` | `rgb(255 255 255 / .045)` + `inset 0 1px 0 rgb(255 255 255/.045)` | Paneles, tiles, pasos, disclosure dentro de una tarjeta |
| `glass-float` | `rgb(24 24 26 / .78)` + blur 32 px + filo de luz + `0 24px 60px -16px rgb(0 0 0/.6)` | Diálogos, sheets, inspector flotante. Única capa con sombra |
| `--popover` | `#262626` | Menús, tooltips, select |
| `--background` | `#0b0b0b` | Fondo base del documento |

El material del cristal solo se reconoce por tres cosas: su tinte, el blur de lo que pasa detrás y la línea de luz que recoge su canto superior. Sin texturas, sin ruido, sin degradados dentro de las tarjetas.

## Color

| Token | Valor | Papel |
| --- | --- | --- |
| `--foreground` | `#f5f5f5` | Texto principal |
| `--muted-foreground` | `#8f8f8f` | Etiquetas, metadatos, iconos en reposo |
| `--primary` / `--primary-foreground` | `#fafafa` / `#0a0a0a` | Botón principal: blanco con texto negro |
| `--secondary`, `--muted` | `#1f1f1f` | Rellenos neutros |
| `--accent` | `#262626` | Hover de menús e items |
| `--control-fill` / `-hover` | `rgb(255 255 255/.06)` / `.1` | Campos y botón `outline` (que no tiene contorno) |
| `--border`, `--control-line`, `--sidebar-border` | `transparent` | Por diseño |
| `--signal`, `--ring` | `#5aa2e6` | Progreso, enlaces destacados, anillo de foco |
| `--success` | `#3ecf8e` | Estado completado |
| `--warning` | `#f5b544` | Aviso |
| `--destructive` | `#ff6467` | Error, acción destructiva (en botón: `destructive/60`) |

Escala de neutros de uso diario como opacidades de `foreground`: `0.025` (bloque de mensaje), `0.04` (hover de fila, marco de thumbnail), `0.06` (chip, composer), `0.08` (hover de icono), `0.1` (seleccionado, track de meter), `0.15` (puntos del manta vacío).

## Tipografía

- Interfaz: **Inter Variable** (`--font-body`). Mono: **Geist Mono Variable**.
- `text-sm` redefinido a **13 px** con interlineado 1.25 rem. `text-xs` 12 px. Metadatos mono a `text-[11px]`, contadores en pestañas a `text-[10px]`.
- Pesos: regular y `font-medium`; casi nunca `semibold` (solo `**negrita**` dentro de mensajes).
- Títulos de vista: `text-sm font-medium`, truncados. Títulos de panel: `text-xs text-muted-foreground` (el título susurra; el contenido habla).
- Cifra protagonista (`Stat`): `font-mono text-3xl font-medium tracking-tight tabular-nums leading-none`.
- La portada cambia a **Helvetica Neue** y `text-sm` de 14 px.

## Geometría

`--radius: 0.75rem` (12 px) y todo derivado: `sm` = 0.6×, `md` = 0.8×, `lg` = 1×, `xl` = 1.4×, `2xl` = 1.8×.

| Elemento | Radio |
| --- | --- |
| Tarjetas del shell, diálogos, sheets, composer | `rounded-2xl` |
| Paneles `pane`, stats, alertas, bloques de mensaje | `rounded-xl` |
| Items del rail, thumbnails, chips en bloque, tabs list | `rounded-lg` |
| Botones, campos, tooltips, menús | `rounded-md` |
| Chips, meters | `rounded-full` |

Espaciado: shell con `p-1.5 md:p-2` y `gap-2` entre tarjetas; cuerpo de página `px-3 @3xl:px-4`, `gap-2.5` entre paneles; padding de panel `3.5` (14 px).

## Sombras

`shadow-2xs`, `shadow-xs` y `shadow-sm` están anulados: las superficies son planas. Solo `shadow-float` existe, para lo que flota sobre la página.

## Movimiento

- Transiciones de color 150 ms. Paneles que se pliegan: 300 ms con `cubic-bezier(0.32, 0.72, 0, 1)`.
- Entradas con `tw-animate-css`: `fade-in-0 zoom-in-95` y `slide-in-from-*-2`.
- Loader de cuadrados (1,2 s), `text-shimmer` (2,4 s), `bar-sweep` (1,8 s) para progreso indeterminado.
- Con `prefers-reduced-motion`, todo eso se detiene y queda una versión estática legible.

## Iconografía y marca

- Iconos pixel en una cuadrícula ~7×7 centrada en caja cuadrada, `fill="currentColor"`, tamaño por defecto `size-4` (en botones pequeños `size-3.5`).
- El logotipo es también un mosaico de rectángulos redondeados: los iconos se ven como hermanos del logo.
- El manta (raya) es el animal de la marca: aparece en 3D en la portada y como **matriz de puntos** (`fill-foreground/15`, celdas de 3,5 px cada 6 px) en los estados vacíos.
