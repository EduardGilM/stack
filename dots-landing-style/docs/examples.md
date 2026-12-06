# Ejemplos de uso

Invoca la skill con el mecanismo del host o pide al agente que lea su `SKILL.md`.

## Una landing

> Usa Dots Landing Style para una landing de una sabana al atardecer. Solo la imagen, sin nada encima.

El agente copia `assets/starter/` y escribe `src/scenes/01-sabana.glsl`: sol que palpita sobre el horizonte, calima, acacias, jirafas cruzando y bandadas de pájaros. Después compila, renderiza dos instantes, revisa las imágenes y entrega `dist/01-sabana.html`, un archivo autónomo.

## Un pool de escenas

> Usa Dots Landing Style para generarme 20 landings de temáticas distintas: sabana, flores, cerezos, granja, prado…

Se crean 20 escenas numeradas, cada una con su animación (pétalos que caen, molino que gira, ráfagas sobre el prado…). El agente revisa una hoja de contacto con todas, entrega `dist/viewer.html` para pasarlas con las flechas y señala las más flojas.

## Monumentos, animales, cielo

> Hazme 30 más: Muralla China, pirámides, París de noche, medusas, eclipse…

En cada escena el protagonista es reconocible y la animación tiene sentido:
- **Torre Eiffel:** hace su destello.
- **Eclipse:** la Luna cubre el Sol y aparece la corona.
- **Medusas:** laten y suben.

## Mejorar escenas flojas

> La cascada sale de ningún lado y no sé qué se mueve en los tulipanes. Arréglalas.

- **Cascada:** se dibuja el origen, un río que baja serpenteando desde un valle hasta el borde del acantilado.
- **Tulipanes:** el movimiento se hace evidente con aspas a velocidad visible, ráfagas que recorren el campo como olas de brillo y tulipanes en primer plano que se doblan.

## Fondo con contenido encima

> Usa Dots Landing Style de fondo para esta portada, con el titular y la caja de chat encima.

La escena deja una zona de calma detrás del texto, con menos brillo y sin destellos. El titular y la caja van en HTML sobre el canvas.

## Revisar sin modificar

> Revisa estas escenas frente a Dots Landing Style. No cambies archivos.

Hallazgos concretos por escena. Por ejemplo:
- protagonista demasiado pequeño;
- costura vertical en la sombra de la duna;
- hileras lejanas convertidas en ruido;
- movimiento comprobado solo en un fotograma.
