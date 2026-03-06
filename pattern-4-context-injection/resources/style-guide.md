# CSS Style Guide

## Naming

- Use BEM notation: `.block__element--modifier`
- Prefix utility classes with `u-` (e.g., `u-hidden`)
- Prefix JavaScript hooks with `js-` (e.g., `js-toggle`)

## Layout

- Use CSS Grid for page-level layout
- Use Flexbox for component-level alignment
- Avoid fixed widths — use `max-width` with fluid defaults

## Colors

- Define all colors as CSS custom properties in `:root`
- Never use hex values directly in component styles
- Maintain a semantic naming layer (`--color-primary`, not `--blue-500`)

## Typography

- Set base font size on `html` (rem units)
- Use `em` for component-internal spacing
- Limit font-weight usage to 400 (regular) and 600 (semibold)
