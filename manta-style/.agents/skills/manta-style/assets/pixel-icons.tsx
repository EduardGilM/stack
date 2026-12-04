import type { ComponentType, SVGProps } from 'react';

/**
 * Chunky pixel icons in the style of the MantaLabs mark: each is a small grid
 * where `#` is a lit square. Horizontal runs are drawn as one rect so no seams
 * show between squares. They fill with currentColor and size like lucide icons.
 */
type PixelIconProps = Omit<SVGProps<SVGSVGElement>, 'children'>;

/** Any of the icons below, for props that take an icon. */
export type PixelIcon = ComponentType<PixelIconProps>;

function pixelIcon(name: string, art: string) {
  const rows = art.trim().split('\n').map((row) => row.trim());
  const height = rows.length;
  const width = Math.max(...rows.map((row) => row.length));
  const side = Math.max(width, height);
  // Centre the art in a square box so every icon sits on the same footprint.
  const dx = (side - width) / 2;
  const dy = (side - height) / 2;

  const runs: { x: number; y: number; w: number }[] = [];
  rows.forEach((row, y) => {
    let start = -1;
    for (let x = 0; x <= row.length; x++) {
      const lit = row[x] === '#';
      if (lit && start < 0) start = x;
      if (!lit && start >= 0) {
        runs.push({ x: start, y, w: x - start });
        start = -1;
      }
    }
  });

  function Icon({ className, ...props }: PixelIconProps) {
    return (
      <svg
        xmlns="http://www.w3.org/2000/svg"
        width={24}
        height={24}
        viewBox={`${-dx} ${-dy} ${side} ${side}`}
        fill="currentColor"
        shapeRendering="crispEdges"
        aria-hidden="true"
        className={className}
        {...props}
      >
        {runs.map(({ x, y, w }) => (
          <rect key={`${x}-${y}`} x={x} y={y} width={w} height={1} />
        ))}
      </svg>
    );
  }
  Icon.displayName = name;
  return Icon;
}
export const PixelMenu = pixelIcon(
  'PixelMenu',
  `
  .......
  #######
  .......
  #######
  .......
  #######
  .......
  `,
);
export const PixelArrowUp = pixelIcon(
  'PixelArrowUp',
  `
  ...#...
  ..###..
  .#####.
  ##.#.##
  ...#...
  ...#...
  ...#...
  `,
);
export const PixelClose = pixelIcon(
  'PixelClose',
  `
  ##...##
  .##.##.
  ..###..
  ...#...
  ..###..
  .##.##.
  ##...##
  `,
);
export const PixelChevronDown = pixelIcon(
  'PixelChevronDown',
  `
  #.....#
  ##...##
  .##.##.
  ..###..
  ...#...
  `,
);
export const PixelCheck = pixelIcon(
  'PixelCheck',
  `
  ......#
  .....##
  #...##.
  ##.##..
  .###...
  ..#....
  `,
);
export const PixelPlus = pixelIcon(
  'PixelPlus',
  `
  ...#...
  ...#...
  ...#...
  #######
  ...#...
  ...#...
  ...#...
  `,
);
export const PixelSearch = pixelIcon(
  'PixelSearch',
  `
  .###...
  #...#..
  #...#..
  #...#..
  .###...
  ....##.
  .....##
  `,
);
