# Patrones de componentes

Recetas del panel en clases de Tailwind v4 sobre los tokens de [`theme.css`](../assets/theme.css). En otro stack, conserva medidas y roles.

## Botones

| Variante | Clases | Uso |
| --- | --- | --- |
| `default` | `bg-primary text-primary-foreground hover:bg-primary/90` | La acción principal: blanco con texto negro |
| `outline` | `bg-(--control-fill) hover:bg-(--control-fill-hover)` | Secundaria. Se llama outline pero es un relleno |
| `secondary` | `bg-secondary hover:bg-secondary/80` | Neutra |
| `ghost` | `hover:bg-accent/50` | Barras de herramientas, iconos |
| `destructive` | `bg-destructive/60 text-white` | Borrar, cancelar trabajo |
| `link` | `text-primary underline-offset-4 hover:underline` | En línea |

Base: `inline-flex gap-1.5 rounded-md text-sm font-medium transition-colors`, foco `ring-[3px] ring-ring/50`, deshabilitado `opacity-50`. Tamaños: `xs` h-6, `sm` h-7, `default` h-8, `lg` h-9; iconos `icon-xs` 24, `icon-sm` 28, `icon` 32, `icon-lg` 36. SVG interior `size-4` (3,5 en `sm`, 3 en `xs`).

**IconButton**: un botón que solo es icono siempre lleva `aria-label` y el mismo texto como tooltip. Por defecto `ghost` + `icon-sm`.

## Campos

- Input: `h-8 rounded-md px-3 bg-(--control-fill)`, sin borde visible, `placeholder:text-muted-foreground`, foco `ring-[3px] ring-ring/50`, texto `text-base md:text-sm` (evita el zoom en iOS).
- Textarea igual, con `field-sizing-content` o crecimiento hasta `max-h-40`.
- Búsqueda: icono pixel `size-3.5` absoluto a `left-2.5`, input con `pl-8`, oculta el botón nativo de cancelar.
- Etiqueta encima en `text-xs text-muted-foreground`; error debajo en `text-destructive`.

## Panel

```tsx
<section className="pane min-w-0 overflow-clip rounded-xl text-sm">
  <header className="flex min-h-10 items-center gap-2 px-3.5 pt-1.5">
    <h2 className="truncate text-xs leading-5 text-muted-foreground">Fuentes</h2>
    <span className="font-mono text-[11px] text-muted-foreground tabular-nums">128</span>
    <div className="ml-auto flex items-center gap-1">{/* acciones */}</div>
  </header>
  <div className="px-3.5 pt-1.5 pb-3.5">{/* contenido */}</div>
</section>
```

- Título pequeño y apagado; al lado un fact en mono (recuento, precio). `flush` quita el padding para tablas y listas a sangre.
- **Disclosure**: mismo `pane rounded-xl`; disparador `min-h-9 px-3` con icono 3,5, título `font-medium`, resumen truncado apagado y chevron que rota 180° al abrir. Hover `foreground/[0.04]`.
- `SectionLabel`: `text-xs font-medium text-muted-foreground`. Viñetas con marcador `muted-foreground/50`.

## Cifras y facts

- **Stat**: `pane rounded-xl p-3.5 min-h-28`, cifra grande mono arriba, etiqueta `text-xs` abajo a la izquierda y un dato secundario mono a la derecha. En rejilla con `gap-2`.
- **Meta**: línea `font-mono text-[11px] text-muted-foreground` con facts separados por ` · `, saltando los vacíos.
- **Facts**: `dl` en `grid-cols-[auto_minmax(0,1fr)] gap-x-4 gap-y-1.5 text-xs`, etiqueta apagada, valor pleno con `overflow-wrap:anywhere`.

## Progreso y estado

- **Meter**: track `h-1 rounded-full bg-foreground/10`; relleno `bg-signal` (o `foreground/70`, `success`, `warning`, o el color de un dato) con transición de anchura de 700 ms. Indeterminado: barrido `bar-sweep` blanco al 50 % sobre un cuarto del ancho. Con `role="progressbar"` si no hay cifra visible.
- **MeterRow**: etiqueta y cifra mono en una línea, barra debajo; seleccionable con `hover:bg-accent/60`, activa `bg-accent`.
- **Status**: `text-xs`, apagado en reposo; con `live` pasa a texto pleno con el loader delante.
- **Working**: loader + texto con `text-shimmer`, para «Buscando fuentes…».
- **Spinner**: `square-loader size-2.5` de 4 `<i>` que se encienden en orden 1-2-4-3, color heredado.

## Chips y pestañas

- Chip: `h-6 rounded-full px-2.5 text-xs bg-foreground/[0.06] hover:bg-foreground/[0.1]`; seleccionado se invierte a `bg-foreground text-background` con `aria-pressed`. Variante bloque (`min-h-8 w-full rounded-lg`) para respuestas largas.
- Tabs: lista `h-8 rounded-lg p-0.5 bg-muted`; trigger `rounded-md text-xs font-medium text-muted-foreground`, activo `bg-foreground/10 text-foreground`. Variante `line` con una barra de 2 px bajo el activo.

## Listas y tablas

- Filas sin separadores: `hover:bg-foreground/[0.04]`, seleccionada `bg-accent`.
- Cabecera de tabla `h-8 text-xs font-normal text-muted-foreground`, primera y última celda con `pl-3.5`/`pr-3.5` para alinearse con el título del panel.
- En listas de navegación (trabajos), el dato mono a la derecha se oculta en hover para mostrar una acción de icono `size-6` en su lugar.
- Miniaturas: rejilla `repeat(auto-fill, minmax(9.5rem, 1fr)) gap-2`, marcos 4:3 `rounded-lg bg-foreground/[0.04]` con `object-contain`.

## Enlaces

Tres tonos: `plain` (texto normal con subrayado al 30 % que se completa en hover), `signal` (el azul, cuando el enlace es el objeto de su línea), `muted` (secundario, se aclara en hover). Externos con icono pixel de salida `size-3`.

## Mensajes

- Texto del asistente sin burbuja; código en línea `rounded-sm bg-muted px-1 font-mono text-[0.85em]`.
- Un bloque de pregunta o tarjeta dentro del hilo: `rounded-xl bg-foreground/[0.025] p-3 gap-3`, con chips como respuestas rápidas.

## Avisos y vacíos

- Alert: `rounded-xl px-3.5 py-2.5 bg-foreground/[0.03]`; destructivo `bg-destructive/5 text-destructive` con su único contorno tenue (`destructive/30`).
- EmptyState en tres tamaños: `page` (centrado, con la manta de puntos y una acción), `panel` (icono en cuadro `size-8 rounded-lg bg-muted` y dos líneas), `inline` (una línea apagada `text-xs`). Texto `text-balance`, máximo `max-w-sm`.

## Iconos pixel

Se definen como arte ASCII donde `#` es un cuadrado encendido; el generador ([`pixel-icons.tsx`](../assets/pixel-icons.tsx)) agrupa cada racha horizontal en un único `rect` (sin costuras), centra el dibujo en una caja cuadrada y rinde con `crispEdges`.

```ts
export const PixelPlus = pixelIcon('PixelPlus', `
  ...#...
  ...#...
  ...#...
  #######
  ...#...
  ...#...
  ...#...
`);
```

Reglas para dibujar uno nuevo: cuadrícula de 7×7 (hasta 9 si hace falta detalle), trazos de un píxel, simetría cuando la forma la tenga, lectura clara a 16 px. Mismo tamaño óptico que el resto del set. Iconos habituales: menú, flecha arriba, cerrar, check, chevrons, más, buscar, panel izquierdo, enlace externo, archivo, recargar, globo, imagen, descarga, ojo, cpu, stop, play, papelera, destello.

## Datos y gráficos

- Monocromo por defecto; color solo cuando codifica algo (un país, una categoría) y entonces con una paleta propia de baja saturación sobre el fondo oscuro.
- Barras y marcas finas; ejes y etiquetas en `text-[11px]` mono apagado; sin rejilla pesada.
- Un gráfico vive dentro de un `pane`, con su titular (qué se ve y por qué importa) en la cabecera del panel.
