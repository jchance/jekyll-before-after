# Changelog

All notable changes to this project will be documented in this file.
This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.1.0] - 2026-11-28

### Fixed
- Pages with only vertical sliders now get the component script and stylesheet. The injector matched the exact string `<img-comparison-slider>` and missed `<img-comparison-slider direction="vertical">`.
- Attribute values are HTML-escaped. Before, a value like `before='/a" onerror="alert(1)'` could break out of the `src` attribute.
- Liquid variables now resolve (`before=page.before_image`, `before={{ x }}`). Before, `{{ x }}` rendered as `src="{{"`.
- Site-relative paths now get the site `baseurl`, like the `relative_url` filter. Full URLs are untouched.
- A missing or empty `before` or `after` logs a warning naming the page and renders nothing, instead of rendering an empty `src`. An invalid `start` logs a warning and uses the default position. Neither stops the build.
- The 1.0.0 changelog claim of "better accessibility" and the README's "fully accessible" wording overstated the component. See Added.

### Added
- `alt_before` and `alt_after` (defaults `Before` and `After`), `width`, `height`, `loading` (default `lazy`), `start` (maps to the component's `value`) and `aria_label` options.
- `role="slider"`, `aria-valuemin`, `aria-valuemax`, `aria-valuenow` and `aria-orientation` on the slider, with `aria-valuenow` kept in step by a small script that listens for the component's `slide` event. The script is added once per page. It has not been tested in a browser or with a screen reader.
- `before_after:` settings in `_config.yml`: `inject`, `script_url`, `style_url`, `script_integrity`, `style_integrity`, `aria_sync`.
- Test suite for the current implementation, a `Rakefile` and a GitHub Actions workflow (Ruby 3.1 to 3.3).

### Changed
- The component is pinned to img-comparison-slider 7.8.2 (was the floating `@7`) and loaded with `integrity` and `crossorigin="anonymous"`. Version 8.x uses the same markup, but 7.8.2 was kept because it hasn't been tried in a browser here.
- Images now carry `loading="lazy"` by default. Pass `loading=eager` for images above the fold.
- Minimum Ruby is 3.0 (was 2.7).
- README and gemspec no longer say the plugin has no external dependencies. It loads a third-party component from a CDN unless you self-host.

### Removed
- `BeforeAfterGenerator` and the `site.data['before_after_css']` it set. Nothing used it, and it styled the removed 0.1.0 classes.
- `Gemfile.lock` from version control, and the nonexistent `_before-after.scss` from the gemspec file list.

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
- `before`, `after` and `orientation=vertical` keep working. These options were removed and are now ignored: `start`, `before_label`, `after_label`, `srcset_before`, `srcset_after` and `sizes` (`start` returned in 1.1.0).
- `orientation=vertical` now sets `direction="vertical"` on the component. Overlay labels are gone, so any `before_label` and `after_label` text no longer shows.
- `alt_before` and `alt_after` were ignored in 1.0.0 (alt text was always "Before" and "After"). Fixed in 1.1.0.
- The `.before-after` classes and `--ba-*` custom properties no longer exist. Style the component with its own properties (`--divider-width`, `--handle-width` and so on, see README).
- The page now loads a script and stylesheet from unpkg.com, so a strict Content Security Policy needs to allow that host.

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
