# Changelog

All notable changes to this project will be documented in this file.
This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.0.0] - 2026-08-29

### Changed
- **MAJOR: Refactored to use [img-comparison-slider](https://github.com/sneas/img-comparison-slider) web component**
  - Replaced custom JavaScript implementation with proven, battle-tested web component
  - Dramatically simplified codebase (no custom JS initialization needed)
  - Improved performance and reliability
  - Better accessibility with native web component semantics

### Added
- `orientation="vertical"` attribute for vertical comparisons
- Automatic CDN injection of img-comparison-slider library (no manual setup required)
- Full CSS custom property theming support via img-comparison-slider

### Removed
- Custom JavaScript slider implementation
- `_before-after.scss` (styling now via CSS custom properties)
- Configurable start position, overlay labels, srcset attributes (use CSS for customization)
- ResizeObserver logic (handled by web component)

### Migration Guide
If upgrading from 0.1.0:
- All existing `{% before_after %}` tags work unchanged
- Custom styling should migrate to CSS custom properties (see README)
- No configuration changes needed — it just works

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
