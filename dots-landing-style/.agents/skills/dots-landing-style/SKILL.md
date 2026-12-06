---
name: dots-landing-style
description: "Genera landings y fondos animados a pantalla completa con estilo de mosaico de cuentas (dot matrix / panel LED) como mantalabs.eu: una escena procedural en GLSL renderizada como rejilla de bolitas de 8 px con paleta escalonada y dithering, hueco suave entre puntos y una animación lenta con sentido narrativo. Úsala cuando se pida una landing o fondo «de puntos», «de bolitas», «tipo mantalabs», «dot matrix», «LED», o un pool/galería de escenas animadas (paisajes, monumentos, animales, cielo…); también para revisar o mejorar escenas de este tipo."
metadata:
  version: "1.0.0"
---

# Dots Landing Style

Una escena a pantalla completa dibujada como un mosaico de cuentas luminosas. Detrás hay una imagen procedural (un shader GLSL) que se muestrea una vez por bolita; delante, un motor fijo que convierte cada muestra en una cuenta con volumen. La escena se mueve despacio y su movimiento **cuenta algo**: el sol se pone, la cascada cae, la manada cruza, el faro barre la noche.

Por defecto la entrega es **solo la imagen**: sin texto, botones ni capas encima. Si el encargo pide contenido sobre el fondo, ver [Contenido encima](references/engine.md#contenido-encima).

## Reglas que no se negocian

1. **El motor no se toca por escena.** Bolita de 8 px CSS × DPR, radio 0,45, luz arriba-izquierda con brillo pequeño, hueco («grout») muestreado de forma continua al 62 %, 15 escalones por canal con dither Bayer 4×4 y ±3,5 % de variación por cuenta. Estas cifras son el estilo; están en [`assets/starter/src/template.html`](assets/starter/src/template.html).
2. **Imagen suave, no dibujo animado.** Degradados, `fbm`, bruma por capas (perspectiva atmosférica), bordes con `smoothstep` de cierto ancho. Nada de bloques planos, costuras verticales rectas ni texturas de camuflaje.
3. **Paleta corta.** 2–4 tonos emparentados por escena; el contraste viene de la luz, no de la cantidad de colores.
4. **Siluetas reconocibles y grandes.** A 8 px por cuenta, un objeto de menos de ~15 cuentas no se lee. El protagonista ocupa una parte generosa del encuadre.
5. **Movimiento con sentido y lento.** Cada cosa que se mueve tiene una causa (viento, agua, luz, vida). Ciclos largos (20–300 s) que vuelven al inicio sin saltos. Nada aparece «de ningún lado»: si cae agua, se ve de dónde viene.
6. **Brillos con moderación.** `sparkle()` solo donde la luz toca (agua, estrellas, nieve, cristal).
7. **Barato.** Un fragmento por cuenta, no por píxel; aun así, nada de `fbm` dentro de bucles grandes.

## Elige la ruta

| Encargo | Qué leer |
| --- | --- |
| Montar el proyecto (motor, build, visor) | [Motor y proyecto](references/engine.md) y copia [`assets/starter/`](assets/starter/) |
| Escribir una escena nueva | [Escribir escenas](references/scene-authoring.md) y [guía visual](references/style-guide.md); mira 2–3 ejemplos de `assets/starter/src/scenes/` |
| Generar un pool de muchas escenas | [Escribir escenas](references/scene-authoring.md#pools-grandes) |
| Revisar, comprobar o arreglar escenas | [Revisión y verificación](references/review.md) |

Resuelve las rutas desde la carpeta de este archivo y lee solo lo que necesites.

## Cómo trabajar

1. Copia `assets/starter/` al proyecto (o reutiliza el existente). Comprueba que `python3 build.py` genera `dist/`.
2. Por cada tema, decide antes de escribir: **qué se ve** (protagonista, planos, hora y paleta) y **qué pasa** (la animación y su causa). Escríbelo en el comentario de cabecera.
3. Escribe `src/scenes/NN-nombre.glsl` con `// title: …` en la primera línea y una función `vec3 scene(vec2 p, float t, vec2 cell)`.
4. `python3 build.py --check` compila cada shader con `glslangValidator` si está disponible.
5. Renderiza con `./shot.sh` en al menos dos instantes, **mira las imágenes** y corrige. Una escena no está terminada hasta que se reconoce a primera vista y su movimiento se entiende.
6. Entrega los HTML de `dist/` (autónomos, sin dependencias), el `viewer.html` para pasarlas con flechas y, si se pide, un ZIP.

## Entrega

Lista las escenas con su animación en una línea, di cuáles has verificado visualmente (y en cuántos instantes) y señala con honestidad las más flojas.
