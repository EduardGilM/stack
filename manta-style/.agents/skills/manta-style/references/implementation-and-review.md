# Integración y revisión

## Montar el tema

1. Tailwind CSS v4 con `@tailwindcss/vite`, `tw-animate-css`, `@fontsource-variable/inter` y `@fontsource-variable/geist-mono` (importadas en el punto de entrada).
2. Copia [`theme.css`](../assets/theme.css) como hoja global. Pon `class="dark"` en `<html>` y `<meta name="theme-color" content="#0a0a0a">`.
3. Si usas shadcn/ui, estilo `new-york`, `baseColor: neutral`, `cssVariables: true`. Después de añadir un componente, revisa sus clases: quita `shadow-xs`/`shadow-md` heredadas de flotantes que no deban tenerla, sustituye `border` visibles por rellenos y cambia sus iconos de lucide por iconos pixel.
4. Copia [`pixel-icons.tsx`](../assets/pixel-icons.tsx) y dibuja los iconos que falten con el mismo generador.
5. Monta el shell (`.backdrop` + tarjetas `glass`) antes que las vistas; las vistas solo usan `pane` y rellenos `foreground/[x]`.

Fuera de Tailwind: define las mismas variables CSS y traduce las utilidades `glass`, `pane` y `glass-float` a clases normales; el resto son medidas.

## Adaptar una interfaz existente

- Delimita el alcance: una petición sobre una pantalla no autoriza a cambiar el framework ni la navegación.
- Conserva etiquetas, nombres accesibles, validaciones y orden de foco.
- Distingue panel y portada: un componente compartido que abra la portada debe recibir `.theme-landing` en su portal.

## Lista de revisión

| Comprobación | Fallo típico |
| --- | --- |
| Sin contornos en el panel | Un `border` con color explícito (`border-white/10`) o el `outline` por defecto de una librería |
| Capas correctas | Un panel con `glass` dentro de otro `glass` (debe ser `pane`); sombras en superficies que no flotan |
| Un solo azul | `signal` usado como fondo de botón, en títulos o en iconos de reposo |
| Acción principal | Botón principal de color en vez de blanco; dos acciones primarias en la misma zona |
| Tipografía | Cuerpo a 14–16 px en el panel; cifras sin mono ni `tabular-nums`; títulos de panel grandes o en negrita |
| Iconos | Iconos de trazo (lucide, heroicons) mezclados con pixel; iconos sin `aria-label` ni tooltip |
| Loader | Spinners circulares, skeletons brillantes o varios estilos de carga distintos |
| Movimiento | Animaciones sin variante para `prefers-reduced-motion` |
| Scroll | Scrollbars visibles; barra superior con línea divisoria en vez del difuminado |
| Foco | Anillo eliminado o sin contraste; debe verse `ring-ring/60` |
| Portada | Texto sobre zona sin calma; caja de chat sin nombre accesible; placeholder tecleado sin `aria-hidden` |
| Contraste | `muted-foreground` sobre `pane` en textos imprescindibles que deberían ser `foreground` |

Corrige el origen (token, variante o componente compartido) en lugar de parchear cada uso, y no apliques resets globales que quiten todas las sombras o filtros: el cristal los necesita.

## Informe

Indica qué se cambió, qué se comprobó en pantalla y qué solo en código. Una revisión de código no prueba la interacción.
