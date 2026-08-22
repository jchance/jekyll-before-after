# Changelog

All notable changes to this project will be documented in this file.
This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [0.1.0] - 2026-08-22

### Added
- `{% before_after %}` Liquid tag for drag-to-reveal image comparison sliders
- Horizontal and vertical orientation support
- Configurable start position (0–100, default 50)
- Before/after overlay labels
- Responsive image support with optional `srcset_before` / `srcset_after`
- Vanilla JS with Pointer Events API (mouse, touch, stylus)
- Keyboard navigation (arrow keys, shift for 1% increments)
- `ResizeObserver` for responsive recalculation
- Click-anywhere-to-jump behavior
- Script deduplication — single `<script>` block per page for multiple sliders
- Accessible: `role="slider"`, `aria-valuenow/min/max`, `tabindex`, alt text
- `_before-after.scss` with CSS custom property theming
- GitHub Pages compatible
