---
name: manta-style
description: "Diseña, implementa o revisa interfaces con el estilo Manta: tema oscuro monocromo, paneles de cristal oscuro flotando sobre un fondo gris, sin contornos (las cosas se distinguen por tono), tipografía compacta con cifras en mono, iconos pixel y un único azul de señal; y una portada inmersiva con un abismo azul en mosaico de cuentas y una caja de chat de cristal. Úsala cuando se pida Manta Style, el estilo de MantaLabs/DataTrain, o un dashboard oscuro de cristal sin bordes; también para revisar componentes frente a ese lenguaje."
metadata:
  version: "1.0.0"
---

# Manta Style

Un lenguaje visual con dos caras que comparten tokens pero no se mezclan:

- **El panel (dashboard)**: oscuro, compacto y monocromo. Tarjetas de cristal oscuro que flotan sobre un fondo gris más claro; dentro, hojas más claras. Nada lleva contorno: una cosa se separa de otra por su tono. Blanco para la acción, gris para la selección y un solo azul (`signal`) reservado a trazos finos: progreso y enlaces.
- **La portada (landing)**: una pregunta, una caja de chat y un abismo azul que cae detrás, dibujado como mosaico de cuentas. Tiene sus propios tokens fijados (`.theme-landing`) para que retocar el panel no la alcance.

Conserva siempre los datos, la navegación y el comportamiento del producto. Los valores de color son de partida; los **roles y las reglas** son lo que define el estilo.

## Reglas que no se negocian

1. **Tono, no línea.** `--border` es transparente: ningún `border` dibuja nada en el panel. Separa con espacio, con una hoja más clara (`pane`) o con un relleno `foreground/[0.04–0.1]`. Los campos están rellenos, no contorneados.
2. **Cristal por capas.** Fondo `.backdrop` (degradado gris `#3e3e40 → #2a2a2c`) → tarjetas `glass` (negro 56 % + blur 40 px + filo de luz superior `inset 0 1px 0 white/8%`) → hojas `pane` (blanco 4,5 %) → capas flotantes `glass-float` (diálogos, sheets), las únicas con sombra.
3. **Monocromo con una señal.** Acción primaria = blanco sobre negro. Selección = gris (`foreground/10`). `signal` azul solo en barras de progreso, enlaces que son el objeto de su línea y el anillo de foco. `success`/`warning`/`destructive` solo para estados.
4. **Compacto.** Cuerpo de 13 px (`text-sm` = 0.8125rem), metadatos a 11–12 px. Controles de 32 px (`h-8`), botones de icono de 28 px. Radio base 12 px y todos los demás derivados de él.
5. **Cifras en mono.** Recuentos, precios, fechas y metadatos en Geist Mono a 11 px con `tabular-nums`; facts unidos por « · ». El texto de interfaz en Inter Variable.
6. **Iconos pixel.** Iconos dibujados como cuadrícula de cuadrados (`shapeRendering="crispEdges"`, `currentColor`), coherentes con el logotipo. No mezcles con iconos de trazo.
7. **Un solo loader.** Cuatro cuadraditos que se encienden por turnos; el texto de una tarea en curso lleva un brillo que lo recorre (`text-shimmer`). Respeta `prefers-reduced-motion`.
8. **Sin scrollbars visibles**, foco siempre visible (`ring-2 ring-ring/60`), tooltips en todo botón que sea solo icono.

## Elige la ruta

| Encargo | Qué leer |
| --- | --- |
| Montar el tema en un proyecto | [Tokens y fundamentos](references/visual-language.md) y copia/adapta [`assets/theme.css`](assets/theme.css) |
| Pantallas o componentes del panel | [Patrones de componentes](references/component-patterns.md) y [composición del shell](references/shell-layout.md) |
| Portada o pantalla de bienvenida | [Portada](references/landing.md) |
| Iconos | [`assets/pixel-icons.tsx`](assets/pixel-icons.tsx) y la sección de iconos de [patrones](references/component-patterns.md#iconos-pixel) |
| Revisar o adaptar una interfaz | [Integración y revisión](references/implementation-and-review.md) |

Resuelve todas las rutas desde la carpeta de este archivo y lee solo lo que necesites.

## Cómo trabajar

1. Identifica si la pieza pertenece al panel o a la portada; no lleves tokens de una a otra.
2. Usa el sistema de componentes del proyecto. El estilo nació sobre React + Tailwind v4 + shadcn/Radix (`new-york`); en otro stack, traduce los roles y utilidades (`glass`, `pane`, `glass-float`, loader) a su equivalente.
3. Compón desde la tarea principal: una barra superior con título y facts, un cuerpo de hojas `pane` en columna con `gap-2.5`. No inventes métricas ni paneles de relleno.
4. Completa estados: hover (`foreground/[0.08]`), seleccionado (`foreground/[0.1]` + texto pleno), deshabilitado (opacidad 50 %), cargando (loader + shimmer), vacío (estado vacío con manta de puntos), error (`destructive`).
5. Comprueba en pantalla si puedes: que no reaparezcan bordes de librerías, que el cristal deje ver el fondo en los huecos y que el azul no se haya extendido más allá de trazos finos. Indica qué has podido verificar y qué no.

## Entrega

Entrega lo pedido (implementación, especificación o revisión), explica en pocas líneas las decisiones que afectan al estilo y qué has comprobado.
