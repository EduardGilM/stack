# Escribir escenas

## Antes de escribir

Responde a dos preguntas en el comentario de cabecera:

- **Qué se ve.** El protagonista y su tamaño (≥ 15–20 cuentas de alto), de 3 a 5 planos de profundidad, la hora del día y una paleta de 2–4 tonos.
- **Qué pasa.** La animación y su causa. Por ejemplo: «El viento recorre el trigo en olas de brillo; las nubes van en la misma dirección». O: «La Luna tapa el Sol en un ciclo de 120 s; en la totalidad salen las estrellas y la corona».

## Orden de composición

Pinta de atrás hacia delante, mezclando con máscaras suaves:

1. **Cielo:** degradado vertical, halo alrededor del sol o la luna (`exp(-d*k)`) y nubes con `fbm` que se desplazan con `t`.
2. **Fondo lejano:** crestas definidas con `fbm(vec2(p.x*k, semilla))`, de color claro y desaturado, mezclado hacia el color del cielo (bruma).
3. **Plano medio:** el protagonista, una silueta SDF con un borde de `smoothstep` de unas 0,004–0,01 unidades.
4. **Suelo o agua:** en perspectiva y con reflejos (ver abajo).
5. **Primer plano:** hierba, flores u hojas grandes que se mueven. Enmarcan la escena y dan escala.
6. **Partículas y luz:** polvo, pétalos, nieve, chispas, `sparkle`.

Para que haya profundidad, cada plano más lejano debe tener menos contraste y acercarse más al color del cielo.

## Recetas

```glsl
// Cresta de montaña con bruma
float ridge = .45 + .12*fbm(vec2(p.x*1.8, 3.));
col = mix(col, mix(vec3(.35,.4,.5), skyCol, .5), smoothstep(ridge+.005, ridge-.005, p.y));

// Suelo en perspectiva: z crece hacia el horizonte hz
float z = 1. / (hz - p.y + .02);
float wx = p.x * z * .3;                 // x de mundo: las hileras convergen
col = mix(col, hazeCol, smoothstep(8., 40., z) * .6);

// Reflejo en agua: refleja la coordenada y ondúlala
vec2 r = vec2(p.x + .004*sin(p.y*120. + t*2.), 2.*hz - p.y);
vec3 refl = sceneAbove(r) * .7;          // reutiliza las funciones del cielo y las siluetas

// Viento que viaja de derecha a izquierda
float gust = smoothstep(.55, 1., .5 + .5*sin(x*1.6 + t*1.1));

// Ciclo largo y suave (sin saltos)
float ph = fract(t / 120.);               // 0..1
float k = smoothstep(.0, .2, ph) * smoothstep(1., .8, ph);

// Evento periódico (relámpago, géiser, salto)
float e = fract(t / 7.);
float flash = exp(-e*18.) * step(.5, hash11(floor(t/7.)));

// Objeto que cruza y vuelve a entrar
float x = uAspect*.5 + .3 - mod(t*.03 + i*.2, uAspect + .6);
```

**Siluetas.** Combina SDF con `min` y `smin`, deforma el borde con `(noise(p*k)-.5)*a` para que no sea geométrico y sombrea dentro con `smoothstep` según la dirección de la luz.

**Seres vivos.** Haz que se muevan de verdad. Las patas alternan con `sin(walk + i*1.7)`, las alas baten con `sin(t*7.)`, la cabeza gira de vez en cuando y el parpadeo es `step(.97, fract(t/5.))`.

## Errores que ya hemos cometido

| Síntoma | Arreglo |
| --- | --- |
| «Parece dibujo animado» | Menos bloques planos: degradados dentro de cada forma, bruma por capas, bordes suaves. |
| Costura vertical recta o sombra cortada | Haz que el límite dependa de `p.y` y de ruido; no uses `step(x, k)` a pelo. |
| Manchas de camuflaje (rocas, musgo) | `fbm` de baja frecuencia y bajo contraste; mezcla al 30–50 %, no al 100 %. |
| Hileras lejanas convertidas en ruido | Más allá de cierto `z`, sustituye el detalle por una textura media suave y bruma. Pon detalle solo delante. |
| Escena demasiado oscura o morada | Sube la luz ambiente; incluso de noche, el cielo cercano al horizonte y el agua deben leerse. |
| Protagonista pequeño | Escálalo hasta que ocupe del 15 al 30 % de la altura. |
| «Sale de ningún lado» (cascada, río) | Dibuja el origen: el río llega desde un valle y se ensancha hacia el borde. |
| «No sé qué se mueve» | Haz el movimiento evidente y coherente: aspas a velocidad visible, ráfagas que se ven en el campo, primer plano que se dobla. |
| Dos animales solapados | Desfasa los ciclos (un tercio de periodo) y separa sus zonas. |
| Objeto en forma de cono, bala o caja | Busca la forma característica: pétalos del hibisco, cresta irregular del pico, tejado a dos aguas del chalet. |
| Error de compilación con `patch`, etc. | Palabras reservadas de GLSL ES 3.00 (ver [motor](engine.md#contrato-de-una-escena)). |

## Pools grandes

Para generar decenas de escenas:

- **Reparte por bloques temáticos** (paisajes, monumentos, animales, cielo y clima, lugares y ambientes), numerados de forma consecutiva. Si tienes subagentes, da a cada uno un bloque de unas 10 escenas con un brief de una línea por escena.
- **Pasa las reglas de este documento y de la [guía visual](style-guide.md)** a cada subagente, junto con 2 o 3 escenas buenas como referencia.
- **Cada subagente verifica sus escenas** con `shot.sh` y borra sus PNG al terminar: `/tmp` se llena enseguida, porque cada render a 1920 × 960 ocupa unos 3 MB. Usa una carpeta propia por subagente y no borres carpetas compartidas.
- **Al final, haz tú una hoja de contacto** de todo el pool (ver [revisión](review.md)). Luego haz una segunda pasada solo sobre las más flojas, con el problema concreto de cada una.

Ideas de temas que funcionan bien:
- **Paisajes:** sabana, cerezo, granja, prado, océano, bosque con niebla, aurora, desierto, lavanda, cascada, tulipanes.
- **Monumentos:** Muralla China, pirámides, torre Eiffel, Taj Mahal, Angkor Wat, moáis, Alhambra.
- **Animales:** ballena, medusas, lobo y luna, koi, búho, estorninos.
- **Cielo:** eclipse, Saturno, nebulosa, cometa, la Tierra desde órbita.
- **Ambientes:** noria, hoguera, farolillos, fuegos artificiales, tren de vapor.
