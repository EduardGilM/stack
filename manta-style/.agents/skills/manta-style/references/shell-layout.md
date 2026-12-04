# Composición del shell

El panel es un conjunto de **tarjetas de cristal flotando** sobre el fondo gris, separadas por un hueco fino por el que se ve ese fondo.

```text
┌ .backdrop  p-1.5 md:p-2  gap-2 ───────────────────────────────────────┐
│ ┌rail┐ ┌panel lateral┐ ┌main (glass rounded-2xl overflow-clip) ─────┐ │
│ │logo│ │ Título  + ⇤ │ │ Topbar h-12: título · facts | centro | acc. │ │
│ │ ▣  │ │ [buscar   ] │ │ ─ (sin línea: la barra difumina lo de abajo)│ │
│ │ ▢  │ │ [All|Act|Dn]│ │ PageBody: columna de panes, gap-2.5          │ │
│ │ ＋ │ │ lista…      │ │  ┌pane rounded-xl┐ ┌pane┐                    │ │
│ │    │ │             │ │  └───────────────┘ └────┘                    │ │
│ │ ⚙  │ │             │ │ Composer (opcional, abajo, max-w-3xl)        │ │
│ └────┘ └─────────────┘ └─────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────────────────────┘
```

## Rail

- `w-12`, `glass rounded-2xl py-2`, columna centrada con `gap-1`. Oculto en móvil (`hidden md:flex`).
- Arriba la marca (≈15 px de alto). Luego un item por sección: `size-8 rounded-lg text-muted-foreground`, hover `bg-foreground/[0.08] text-foreground`, activo `bg-foreground/[0.1] text-foreground` + `aria-current="page"`.
- Tooltip a la derecha con el nombre de cada sección.
- Un hueco, el botón «nuevo» (`+`), `mt-auto` y Ajustes al fondo.
- Un trabajo en curso se marca con el loader de cuadrados en miniatura (`size-[7px]`) en la esquina superior derecha del icono.

## Panel lateral

- `w-64 glass rounded-2xl`, cabecera `h-12` con título `text-sm font-medium` y acciones de icono.
- Búsqueda (input relleno con icono pixel a `left-2.5`) y tabs segmentadas a ancho completo con contador mono a 10 px y opacidad 60 %.
- Se pliega animando `width`/`margin-left`/`opacity` en 300 ms; cerrado lleva `inert`. Atajo ⌘/Ctrl+B. Su estado se guarda en `localStorage`.

## Página

- `Page`: `@container/page flex h-full flex-col`.
- `Topbar`: `h-12 px-3`, título `text-sm font-medium` truncado, a su lado estado (`Status`) y facts (`Meta`); centro opcional para un selector; acciones a la derecha con `gap-1.5`. Detrás, una capa `backdrop-blur-xl` enmascarada (`mask-image: linear-gradient(to bottom, black 60%, transparent)`) hace que lo que se desplaza bajo la barra se difumine, sin dibujar ninguna línea.
- `PageBody`: se desplaza por detrás de la barra (`-mt-12 pt-12`), columna con `gap-2.5`, `px-3 pb-3` y `px-4 pb-4` cuando el contenedor es ≥ 3xl. Variante `fill` para vistas que gestionan su propio scroll (hilo de chat, mapa).

## Móvil

- El rail y el panel lateral se convierten en un `Sheet` desde la izquierda, abierto con el icono de menú de la Topbar.
- Sheets: `glass-float rounded-2xl` separados 8 px de los bordes (`inset-y-2 left-2`), nunca pegados al canto de la pantalla.

## Capas flotantes

| Capa | Tratamiento |
| --- | --- |
| Diálogo | `glass-float rounded-2xl max-w-xl max-h-[90dvh]`, centrado; cabecera `min-h-11` con título y cierre (`PixelClose`) |
| Sheet | `glass-float rounded-2xl`, inset 8 px, overlay `bg-black/60` |
| Spotlight (una cosa en el centro) | overlay `bg-black/30 backdrop-blur-xl`, contenido en `top-[46%]`, entra con `fade + zoom-95 + slide-from-bottom-3` en 300 ms; el contenedor en sí no se dibuja |
| Tooltip | `bg-popover rounded-md px-2 py-1 text-xs shadow-float`, retardo 300 ms, `sideOffset` 6 |
| Menú / select | `bg-popover rounded-md p-1`, items `rounded-sm py-1.5 px-2`, foco `bg-accent` |

## Composer de chat

Abajo del hilo, `max-w-3xl mx-auto px-4 pb-3`: `rounded-2xl bg-foreground/[0.06]` que sube a `0.09` con `focus-within`; textarea transparente sin anillo que crece hasta `max-h-40`; botón de enviar redondo (`rounded-full`) blanco con flecha pixel. Enter envía, Shift+Enter salta de línea, respeta `isComposing`.
