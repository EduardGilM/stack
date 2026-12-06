# Revisión y verificación

## Ciclo por escena

```sh
python3 build.py --check                      # compila cada shader
./shot.sh dist/21-muralla.html /tmp/mi-dir/21-a.png 20
./shot.sh dist/21-muralla.html /tmp/mi-dir/21-b.png 33   # segundo instante: ¿se mueve lo que debe?
magick /tmp/mi-dir/21-a.png -resize 960x480 /tmp/mi-dir/21-a.jpg   # más ligera para mirarla
```

Mira la imagen; no basta con que compile. Si `shot.sh` devuelve un PNG vacío, abre la página con `--dump-dom` y busca `data-err`, donde está el log del compilador. Algunos visores cachean las imágenes por nombre, así que usa un nombre nuevo en cada render.

## Hoja de contacto de un pool

```sh
D=/tmp/hoja; mkdir -p $D
for f in dist/[0-9]*.html; do n=$(basename $f .html)
  (./shot.sh $f $D/$n.png 25 && magick $D/$n.png -resize 400x200 $D/$n.png) &
done; wait
montage $(ls $D/*.png | sort -V) -tile 5x6 -geometry 360x180+3+3 -background '#222' $D/hoja.jpg
```

Con `montage`, pon la salida **al final** y no uses `xargs`: añadiría los archivos detrás del nombre de salida y sobrescribiría una de las capturas. Borra los PNG al terminar.

## Lista de comprobación

- [ ] Se reconoce el tema a primera vista, en miniatura.
- [ ] El protagonista es grande y tiene una forma característica.
- [ ] Hay 3 o más planos de profundidad con bruma creciente.
- [ ] Usa una paleta de 2–4 tonos coherente con una luz.
- [ ] No hay costuras rectas, bloques planos, camuflaje ni zonas de ruido.
- [ ] No queda demasiado oscura: el horizonte y el agua se leen.
- [ ] La animación se entiende y tiene causa; se ha comprobado en dos instantes.
- [ ] Nada aparece de la nada y nada se solapa de forma rara.
- [ ] Funciona en panorámico y en una ventana más estrecha: centra el protagonista, deja que el fondo continúe hacia los lados y usa `uAspect` para repartir los objetos.
- [ ] No hay texto ni capas encima, salvo que se pidan.

## Al informar

Di qué escenas has visto renderizadas y en cuántos instantes, cuáles quedan más flojas y por qué. No des por comprobado un movimiento que solo has visto en un fotograma fijo.
