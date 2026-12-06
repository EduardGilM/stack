# Guía visual

## La referencia

mantalabs.eu: un abismo azul que gira, dibujado como un mosaico de cuentas. Lo que hace que se vea bien:

- **Cuentas densas.** Ocupan cerca del 90 % de la celda y el hueco es el mismo color, apagado. Visto de lejos, el mosaico se lee como una imagen continua; de cerca, como un panel LED.
- **Pocos tonos.** Usa una rampa de 9 azules cuantizada en 15 escalones con dither. Por eso los degradados tienen ese grano ordenado tan característico.
- **Imagen blanda.** Ruido plegado sobre sí mismo (domain warping), anillos y haces de luz, sin un solo borde duro.
- **Movimiento lento.** Las corrientes se desplazan a 0,02 unidades por segundo y el giro es de 0,02 rad/s; solo los destellos son rápidos.
- **Destellos con sentido.** Aparecen únicamente donde hay luz.

## Cómo trasladarlo a escenas figurativas

- Una escena es un **cuadro con atmósfera**, no una ilustración vectorial. Piensa en luz, bruma y volumen antes que en contornos.
- **Paleta:** elige una luz (amanecer dorado, noche azul, mediodía claro) y deriva de ella todos los colores. Las sombras se tiñen del color del cielo. Sin negros puros salvo en siluetas a contraluz, y aun así teñidos (`vec3(.12,.04,.07)`).
- **Contraste:** el tono más claro de la escena ocupa poco espacio (sol, ventanas, espuma, brillos). Los medios tonos dominan.
- **Siluetas a contraluz:** funcionan muy bien a 8 px por cuenta (acacias, monumentos al atardecer, animales). Dales detalle en el contorno: copa irregular, patas, cuernos, ventanas.
- **Escala:** a 1920 px hay unas 240 × 120 cuentas, así que el protagonista ocupa por lo menos de 20 a 40 cuentas de alto. Los detalles de una o dos cuentas se pierden en el dither o parecen ruido.
- **Primer plano:** algo grande y cercano que se mueve (hierba, flores, hojas, rocas) da escala y profundidad.
- **Brillo:** las luces cálidas sobre fondos fríos (farolillos, ventanas, lava) son lo que mejor luce en este estilo. Aprovéchalo.

## Animación

- **Una idea principal y dos o tres secundarias.** Por ejemplo, en un faro: el haz que barre como idea principal, y las olas que rompen y las nubes que pasan como secundarias.
- **Velocidades:** nubes de 0,02 a 0,06 u/s, agua de 1 a 3 rad/s en las ondas, viento de 1 a 1,5 rad/s en las ráfagas, y seres vivos a su ritmo natural, pero calmado.
- **Eventos periódicos** (relámpagos, géiser, saltos, aullidos): cada 5–20 s, con una parte de aviso, un clímax y un final.
- **Ciclos de luz** (atardecer → noche, amanecer): 90–300 s, con la mayor parte del tiempo en la fase bonita.
- **Coherencia:** el viento mueve en la misma dirección las nubes, la hierba, el humo y los pétalos.
