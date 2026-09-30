---
paths:
  - "**/*.css"
---

# CSS conventions

- Class names use BEM: `.block__element--modifier`.
- Utility classes start with `u-` (for example `u-hidden`), and JavaScript hooks start with `js-`.
- Page layout uses CSS Grid. Component alignment uses Flexbox.
- Widths use `max-width` with fluid defaults, not fixed widths.
- Colors are CSS custom properties in `:root` with semantic names such as `--color-primary`.
- The base font size is set on `html`, and component spacing uses `em`.
- Font weights are 400 and 600.
