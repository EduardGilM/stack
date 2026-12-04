# Manta Style

Una skill de diseño de interfaces para agentes, extraída de MantaLabs (DataTrain): un panel oscuro y monocromo de tarjetas de cristal sin contornos, con tipografía compacta, cifras en mono, iconos pixel y un único azul de señal; y una portada inmersiva con un abismo azul en mosaico de cuentas y una caja de chat de cristal.

[Instalación para agentes](docs/installation.md) · [Ejemplos](docs/examples.md) · [Instrucciones de la skill](.agents/skills/manta-style/SKILL.md)

## Inicio rápido

Desde la raíz del **proyecto de destino**:

```sh
npx skills add EduardGilM/stack --skill manta-style
```

O para un agente concreto:

```sh
npx skills add EduardGilM/stack --skill manta-style --agent claude-code
```

Para instalación manual o agentes sin descubrimiento de skills, sigue la [guía de instalación](docs/installation.md).

## Pide el trabajo

> Usa Manta Style para montar el dashboard de este proyecto: rail, lista lateral y vista principal con paneles.

> Usa Manta Style para crear una portada con una pregunta, una caja de chat y el abismo detrás.

## Lenguaje visual

- **Tono, no línea**: nada lleva contorno; las cosas se separan por su relleno.
- **Cristal por capas**: fondo gris → tarjetas de cristal oscuro → hojas más claras → capas flotantes con sombra.
- **Monocromo con una señal**: blanco para la acción, gris para la selección, un solo azul para progreso y enlaces.
- **Compacto**: cuerpo de 13 px en Inter, cifras y metadatos en Geist Mono con números tabulares.
- **Pixel**: iconos de cuadrícula hermanos del logotipo, un loader de cuatro cuadrados, una manta de puntos en los vacíos.
- **Portada aparte**: Helvetica, caja de chat de cristal claro, nav mate clara y un mar en mosaico de cuentas con una rampa de 9 azules.

## Estructura

```text
manta-style/
├── README.md
├── docs/
│   ├── installation.md
│   └── examples.md
└── .agents/skills/manta-style/
    ├── SKILL.md
    ├── agents/openai.yaml
    ├── assets/
    │   ├── theme.css          # tokens + utilidades glass/pane/loader (Tailwind v4)
    │   └── pixel-icons.tsx    # generador de iconos pixel (React)
    └── references/
        ├── visual-language.md
        ├── shell-layout.md
        ├── component-patterns.md
        ├── landing.md
        └── implementation-and-review.md
```

El contenido que se instala es `.agents/skills/manta-style/`. Los assets son puntos de partida opcionales: la skill funciona igual en otro stack traduciendo roles y medidas.

La skill sigue el [formato Agent Skills](https://agentskills.io/specification). Para comprobar el descubrimiento sin instalar, ejecuta desde esta carpeta:

```sh
npx skills add . --skill manta-style --list
```
