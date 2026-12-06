# Stack

Colección de skills reutilizables para agentes de programación y diseño.

## Skills

| Skill | Propósito | Documentación |
| --- | --- | --- |
| [Trace Style](trace-style/README.md) | Diseñar, implementar y revisar interfaces con componentes planos, bordes discretos y jerarquía clara. | [Instalación](trace-style/docs/installation.md) · [Ejemplos](trace-style/docs/examples.md) |
| [Manta Style](manta-style/README.md) | Dashboard oscuro de cristal sin contornos, cifras en mono, iconos pixel, una sola señal azul y portada con abismo en mosaico de cuentas. | [Instalación](manta-style/docs/installation.md) · [Ejemplos](manta-style/docs/examples.md) |
| [Dots Landing Style](dots-landing-style/README.md) | Landings y fondos animados a pantalla completa en mosaico de cuentas (dot matrix) estilo mantalabs: escenas GLSL procedurales con paleta escalonada, dithering y animación con sentido. | [Instalación](dots-landing-style/docs/installation.md) · [Ejemplos](dots-landing-style/docs/examples.md) |

## Instalación

Desde el proyecto que recibirá la skill:

```sh
npx skills add EduardGilM/stack --skill trace-style
npx skills add EduardGilM/stack --skill manta-style
npx skills add EduardGilM/stack --skill dots-landing-style
```

Puedes indicar un agente concreto con `--agent codex`, `--agent claude-code` o `--agent cursor`. La [guía de instalación](trace-style/docs/installation.md) también explica la copia manual y la carga en otros agentes.

Cada carpeta contiene una distribución independiente, con su documentación, instrucciones y referencias. Conserva las carpetas ocultas `.agents/` al copiar o compartir el contenido.
