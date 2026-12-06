# Motor y proyecto

## Estructura del proyecto

Copia `assets/starter/` tal cual a la carpeta de trabajo:

```text
proyecto/
├── build.py              # src/ → dist/*.html autónomos + index.html + viewer.html
├── shot.sh               # renderiza un fotograma a PNG con Chrome headless
└── src/
    ├── template.html     # el motor (no se toca por escena)
    ├── viewer.html       # visor con flechas, fundido y #N en la URL
    └── scenes/
        └── NN-nombre.glsl
```

- `python3 build.py` → un HTML por escena en `dist/`, más `index.html` (lista) y `viewer.html`.
- `python3 build.py --check` → además compila cada shader con `glslangValidator` (paquete `glslang`). Sin él no hay comprobación estática; usa entonces `shot.sh`, que deja el error en `data-err`.
- Las escenas se ordenan por el número inicial (`100-x` va después de `99-y`).
- El título sale de la primera línea: `// title: Faro en la tormenta`.

## Las dos pasadas

1. **Escena → textura.** La rejilla mide `ceil(ancho / bead) × ceil(alto / bead)`, con `bead = round(8 × DPR)`. El shader de escena pinta **un píxel por cuenta** en una textura RGBA8 con filtrado lineal. Tras llamar a `scene()`:
   - cuantiza cada canal a 15 escalones con dither Bayer 4×4: `floor(col*15 + (bayer4(cell)-.5)*.9 + .5)/15`;
   - multiplica por `.965 + .07*hash12(cell+3.3)`: ninguna cuenta es idéntica.
2. **Cuentas → pantalla.** Por cada píxel real:
   - toma el color de su cuenta (centro de celda);
   - el hueco es `texture(tScene, g/uGrid) * .62`, muestreado de forma **continua**, así que no hay cuadrados entre cuentas;
   - la cuenta es un círculo de radio 0,45 con antialias de 1,25 px;
   - la cara recibe luz arriba-izquierda (`1.10 - .26*smoothstep(0,.75,lit)`) y un brillo de 0,05.

Estas cifras salen del shader de mantalabs.eu. No las ajustes por escena: si una escena se ve mal, el problema está en la escena.

## Contrato de una escena

```glsl
// title: Nombre visible
// Qué se ve y qué pasa (1–3 líneas en el idioma del proyecto).

vec3 scene(vec2 p, float t, vec2 cell){
  ...
  return col;   // RGB lineal 0..1 (se recorta)
}
```

- `p.x`: centrado, de `-uAspect/2` a `+uAspect/2`. `p.y`: de 0 (abajo) a 1 (arriba). La unidad es la altura de pantalla, así que una forma conserva su proporción en cualquier ventana.
- `t`: segundos desde la carga. Con `?t=12` en la URL el tiempo queda congelado (para previsualizar).
- `cell`: índice entero de la cuenta, para aleatoriedad por cuenta (`sparkle`, estrellas).
- Uniformes disponibles: `uAspect` (ancho/alto de la rejilla), `uRes` (rejilla en cuentas), `uTime`.

Funciones del preludio: `hash11`, `hash12`, `hash22`, `noise`, `fbm` (5 octavas), `rot`, `sdCircle`, `sdBox`, `sdSeg`, `sdEllipse`, `smin`, `fill` (máscara casi dura), `bayer4`, `sparkle(cell, t, densidad, velocidad)`, y las constantes `PI` y `TAU`. Puedes declarar funciones propias encima de `scene`.

GLSL ES 3.00 (WebGL2). No nombres variables con palabras reservadas: `patch`, `sample`, `input`, `output`, `filter`, `active`, `common`, `partition`, `smooth`, `flat`.

## Visor

`viewer.html` carga las escenas en dos iframes y hace un fundido entre ellas.

- **Controles:** flechas, espacio, Inicio/Fin y F (pantalla completa); clic en la mitad izquierda o derecha, o deslizar en móvil.
- **Título:** muestra el número y el título durante menos de 2 s.
- **URL:** el número de escena va en `#N`, para recargar o enlazar una concreta.

Cada escena pinta un fotograma en cuanto carga y avisa al visor con `postMessage('dot-scene-ready')`. El visor solo cambia de escena al recibir el aviso; así se evita el pantallazo negro, y la escena entra encima de la anterior. Tiene un respaldo de 3 s. No uses `gl.finish()` en ese camino porque bloquea Chrome headless.

## Contenido encima

Si el encargo pide un titular o una caja de chat sobre el fondo, haz como mantalabs:

- Deja una **zona de calma**: en la región que hay detrás del texto, baja el contraste, limita el brillo (`min(col, .35)`) y quita los `sparkle`.
- Pon el contenido en HTML normal, encima del canvas (`position: fixed`), y no dentro del shader.
- Si no se pide nada encima, no añadas nada.

## Rendimiento

Una escena típica corre a 60 fps en un portátil, porque solo hay un fragmento de escena por cuenta (unos 240 × 120). Mantén los bucles cortos, de 16 iteraciones o menos, con SDF baratos dentro; las capas de `fbm` van fuera de los bucles.
