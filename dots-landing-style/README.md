# Dots Landing Style

Una skill para que los agentes generen landings y fondos animados a pantalla completa en mosaico de cuentas (dot matrix / panel LED), al estilo del fondo de mantalabs.eu. Cada escena es un shader GLSL procedural que se dibuja como una rejilla de bolitas de 8 px: paleta escalonada con dithering, hueco suave entre cuentas y una animación lenta con sentido.

[Instalación para agentes](docs/installation.md) · [Ejemplos](docs/examples.md) · [Instrucciones de la skill](.agents/skills/dots-landing-style/SKILL.md)

## Inicio rápido

Desde la raíz del **proyecto de destino**:

```sh
npx skills add EduardGilM/stack --skill dots-landing-style
```

O para un agente concreto:

```sh
npx skills add EduardGilM/stack --skill dots-landing-style --agent claude-code
```

Para instalación manual o agentes sin descubrimiento de skills, sigue la [guía de instalación](docs/installation.md).

## Pide el trabajo

> Usa Dots Landing Style para generarme 20 landings: sabana, flores, cerezos, granja, prado…

> Usa Dots Landing Style para una landing de un faro en una noche de tormenta, solo la imagen.

## Lenguaje visual

- **Cuentas, no píxeles**: bolitas de 8 px CSS con luz arriba-izquierda. El hueco es el mismo color apagado, así que de lejos se lee una imagen continua.
- **Pocos tonos**: 15 escalones por canal con dither Bayer 4×4 y una variación mínima por cuenta.
- **Imagen blanda**: degradados, ruido fbm, bruma por capas y bordes suaves. Nada de dibujo animado.
- **Paleta corta**: 2–4 tonos derivados de una luz (amanecer, noche, mediodía).
- **Protagonista claro**: una silueta grande y característica, que se reconoce en miniatura.
- **Movimiento con causa**: viento, agua, luz o vida, en ciclos lentos que vuelven sin saltos.

## Estructura

```text
dots-landing-style/
├── README.md
├── docs/
│   ├── installation.md
│   └── examples.md
└── .agents/skills/dots-landing-style/
    ├── SKILL.md
    ├── agents/openai.yaml
    ├── assets/starter/          # proyecto de partida listo para copiar
    │   ├── build.py             # src/ → dist/*.html autónomos + index + visor
    │   ├── shot.sh              # render de un fotograma con Chrome headless
    │   └── src/
    │       ├── template.html    # motor WebGL2 de dos pasadas (no se toca por escena)
    │       ├── viewer.html      # visor con flechas y fundido
    │       └── scenes/          # 12 escenas de ejemplo
    └── references/
        ├── engine.md
        ├── scene-authoring.md
        ├── style-guide.md
        └── review.md
```

El contenido que se instala es `.agents/skills/dots-landing-style/`. Las escenas generadas son HTML autónomos, sin dependencias, que funcionan en cualquier navegador con WebGL2.

La skill sigue el [formato Agent Skills](https://agentskills.io/specification). Para comprobar que se descubre sin instalarla, ejecuta desde esta carpeta:

```sh
npx skills add . --skill dots-landing-style --list
```
