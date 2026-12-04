# Portada

Una sola pregunta, una caja de chat y el mar cayendo detrás. La portada se monta **encima** del panel (`fixed inset-0 z-50`) y, al enviar, se desvanece en 600 ms dejando el panel ya cargado debajo.

## Tokens propios

Envuélvela en `.theme-landing` (definida en [`theme.css`](../assets/theme.css)). Fija todo lo que lee para que restyling del panel no la toque:

- Fuente **Helvetica Neue**, `text-sm` de 14 px, `--radius` 10 px.
- Fondo `#060606`, popover `#0d0d0d`, `--accent` azul noche `#131d46`, señal y anillo `#6b7cc4` (lavanda), bordes `#ffffff1f` (aquí sí hay líneas finas).
- Los menús que abre la portada también llevan `.theme-landing`, porque se renderizan en un portal fuera de ella.

## Composición

```text
            ┌──────────────────────────────────────┐
            │ [≡]   ▚▚ MantaLabs   [Open dashboard] │   nav flotante, top-4/5
            └──────────────────────────────────────┘

                   What data do you need?                h1 4xl → 5xl

   ┌──────────────────────────────────────────────────┐
   │ 20 photos of Red Bull cans with segmen▌      [↑] │   chat de cristal, max-w-2xl
   └──────────────────────────────────────────────────┘

         (abismo azul en mosaico de cuentas detrás)
```

### Fondo

- Base CSS (y respaldo sin WebGL): `radial-gradient(90% 90% at 50% 55%, #01040d 0%, #04102a 22%, #0e3a78 62%, #17589f 100%)`: oscuro en el centro, azul claro en los bordes.
- Encima, el canvas del abismo (ver abajo), `pointer-events-none absolute inset-0 aria-hidden`.

### Titular

`text-center text-4xl sm:text-5xl font-medium leading-tight tracking-[-0.03em] text-balance`, con `text-shadow: 0 1px 24px rgb(1 4 13 / .55)` para despegarlo del agua. Una pregunta directa, no un eslogan.

### Caja de chat (cristal claro)

```text
rounded-2xl border border-white/20 bg-gradient-to-b from-white/[0.16] to-white/[0.06]
py-2 pr-2 pl-4 backdrop-blur-xl backdrop-saturate-150
shadow: inset 0 1px 0 white/25%, inset 0 -1px 0 white/5%, 0 24px 70px -24px rgb(1 4 13/.9)
focus-within:border-white/40
```

- Textarea transparente `text-base leading-6`, crece hasta `max-h-40`, `autoFocus`, nombrada por el `h1` (`aria-labelledby`).
- Botón de enviar `size-10 rounded-xl bg-white text-neutral-950` con flecha pixel; deshabilitado `bg-white/20 text-white/60`.
- **Placeholder tecleado**: ejemplos reales escritos letra a letra (28 ms por carácter, cada letra con `fade-in` de 150 ms), se sostiene 1,2 s, se desvanece en 350 ms y pasa al siguiente. Es decorativo (`aria-hidden`); con movimiento reducido, muestra el primero estático. Desaparece en cuanto hay texto.

### Barra de navegación (cristal mate claro)

`rounded-2xl border border-white/30 bg-neutral-200/70 p-2 text-neutral-950 backdrop-blur-2xl backdrop-saturate-50 shadow-[0_10px_40px_-18px_rgba(0,0,0,.7)]`, centrada en `top-4 sm:top-5`:

- Botón de menú `size-10 rounded-lg bg-white/70` (abre accesos directos a secciones del panel).
- Logotipo negro de ~20–22 px de alto con margen generoso.
- «Open dashboard»: `h-10 rounded-lg bg-neutral-900 text-white text-[15px] font-medium px-4 sm:px-5`.

Es la única pieza clara de todo el producto: un contrapunto mate sobre el mar.

## El abismo

Una escena WebGL (three.js) en la que el ojo mira hacia abajo por un embudo de agua: la boca, en los bordes de la pantalla, está iluminada; el centro, detrás de la caja de chat, se hunde en la oscuridad. Mantas, tiburones y un banco de peces pequeños giran alrededor, bajan al centro y vuelven a subir.

Principios para reproducirla o hacer una variante:

1. **Rampa de azules en pasos.** Todo el color sale de una rampa de 9 tonos, del más oscuro al más claro: `#01040d #04102a #08204c #0e3a78 #17589f #2a7cc2 #55a6dc #95d2f0 #e6f7ff`. El tono continuo se cuantiza a ~15 pasos con dithering Bayer 4×4 donde dos tonos se tocan.
2. **Mosaico de cuentas.** El resultado se dibuja como cuentas redondas de 8 px CSS, iluminadas desde arriba a la izquierda, con una «junta» entre ellas al 62 % del color. Cada cuenta varía ±3,5 % para que no haya dos iguales.
3. **Zona de calma.** Un óvalo de ~940×340 px alrededor del titular y la caja de chat apaga destellos y limita el brillo (tono ≤ 0,34) para que el texto siempre se lea.
4. **Vida contenida.** Ondas y haces de luz en la boca del embudo, destellos de una sola cuenta donde las ondas brillan, partículas a la deriva. Los animales tapan la luz según su grosor y se funden con la oscuridad con la distancia (sólidos a 12, desaparecidos a 72 unidades).
5. **Trayectorias no repetitivas.** Cada animal tiene un anillo, profundidad mínima/máxima, giros por vuelta no enteros y sentido propio; así ninguna vuelta es igual.
6. **Accesible y prescindible.** `aria-hidden`, `pointer-events-none`, libera recursos al desmontar, y si no hay WebGL se ve el degradado CSS.

Pase final de cuentas (GLSL), autocontenido:

```glsl
uniform sampler2D tWater; // agua ya cuantizada, 1 texel por cuenta
uniform vec2 uGrid;       // cuentas en horizontal y vertical
uniform float uBead;      // px de dispositivo por cuenta

void main() {
  vec2 g = gl_FragCoord.xy / uBead;
  vec2 f = fract(g);
  vec3 colour = texture2D(tWater, (floor(g) + 0.5) / uGrid).rgb;
  vec3 grout = texture2D(tWater, g / uGrid).rgb * 0.62;
  float px = 1.0 / uBead;
  float bead = 1.0 - smoothstep(0.45 - 1.25 * px, 0.45 + 1.25 * px, length(f - 0.5));
  float lit = length(f - vec2(0.34, 0.68));
  vec3 face = colour * (1.10 - 0.26 * smoothstep(0.0, 0.75, lit))
            + 0.05 * (1.0 - smoothstep(0.0, 0.2, lit));
  gl_FragColor = vec4(mix(grout, face, bead), 1.0);
}
```

Si el proyecto no justifica WebGL, una alternativa fiel es el degradado radial de base con un canvas 2D que pinte la misma rampa en cuentas de 8 px y unas pocas siluetas de manta a la deriva; mantén la zona de calma.

## Salida hacia el panel

- Al enviar: se crea la tarea, la portada pasa a `opacity-0 pointer-events-none` en 600 ms `ease-out` y entonces se desmonta.
- Elegir una sección del menú apunta el panel a esa sección antes de desvanecerse.
