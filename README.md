# jekyll-before-after

A Jekyll plugin that adds a `{% before_after %}` Liquid tag for drag-to-reveal image comparisons. It renders the [img-comparison-slider](https://github.com/sneas/img-comparison-slider) web component (pinned to version 7.8.2) and adds its script and stylesheet to any page that uses a slider. The component is loaded from the unpkg CDN with Subresource Integrity, or from your own files if you self-host (see [Configuration](#configuration)). The plugin works on GitHub Pages only when the site is built by a GitHub Action, since GitHub's own builder doesn't run custom plugins.

## Installation

Add to your `Gemfile`:

```ruby
gem "jekyll-before-after"
```

Add to `_config.yml`:

```yaml
plugins:
  - jekyll-before-after
```

Run `bundle install`.

## Usage

```liquid
{% before_after
  before="/images/before.jpg"
  after="/images/after.jpg"
%}
```

### Options

| Option | Default | Description |
|--------|---------|-------------|
| `before` | _(required)_ | Image shown on the left (horizontal) or top (vertical) |
| `after` | _(required)_ | Image shown on the right (horizontal) or bottom (vertical) |
| `orientation` | `horizontal` | `horizontal` or `vertical` |
| `start` | `50` | Starting divider position, 0 to 100 |
| `alt_before` | `Before` | Alt text for the first image (use `""` for a decorative image) |
| `alt_after` | `After` | Alt text for the second image |
| `aria_label` | `Before and after image comparison` | Accessible name for the slider |
| `width`, `height` | _(none)_ | Added to both images, to reserve space and avoid layout shift |
| `loading` | `lazy` | `lazy` or `eager` |

Quoted values (`before="/a.jpg"`) are literal. Unquoted values are Liquid variables, so `before=page.before_image` and `before={{ page.before_image }}` both work. Unquoted words such as `orientation=vertical` also work. Every value is HTML-escaped. Paths that start with `/` get your site's `baseurl` added, the same way the `relative_url` filter does. Full URLs are left alone.

If `before` or `after` is missing or empty, the tag logs a warning that names the page and renders nothing. The build carries on.

### Examples

#### Horizontal comparison

```liquid
{% before_after
  before="/images/main-street-2018.jpg"
  after="/images/main-street-2024.jpg"
%}
```

#### Vertical comparison

```liquid
{% before_after
  before="/images/building-2015.jpg"
  after="/images/building-2025.jpg"
  orientation="vertical"
%}
```

#### Multiple sliders

You can put several sliders on one page. The script and stylesheet are added once.

## Styling

All visual properties are controlled via CSS custom properties. Target the `img-comparison-slider` element:

```css
img-comparison-slider {
  --divider-width: 4px;
  --divider-color: #fff;
  --handle-width: 60px;
  --handle-height: 60px;
  --handle-opacity: 0.3;
  --handle-shadow: 0 2px 8px rgba(0, 0, 0, 0.35);
}
```

See [img-comparison-slider docs](https://img-comparison-slider.sneas.io/) for all available CSS custom properties.

## Configuration

All settings are optional. Add them under `before_after:` in `_config.yml`:

```yaml
before_after:
  inject: true          # false: don't add the component script and stylesheet
  script_url: https://unpkg.com/img-comparison-slider@7.8.2/dist/index.js
  style_url: https://unpkg.com/img-comparison-slider@7.8.2/dist/styles.css
  script_integrity: ""  # sha384-... for your script_url
  style_integrity: ""   # sha384-... for your style_url
  aria_sync: true       # false: don't add the aria-valuenow script
```

The built-in URLs come with `integrity` and `crossorigin="anonymous"`. If you set your own `script_url` or `style_url`, the plugin leaves integrity off unless you give it a matching hash. To self-host, copy `dist/index.js` and `dist/styles.css` from the npm package into your site and point the two URLs at them. To load everything yourself, set `inject: false` and include both files in your layout.

## Accessibility

The component makes the slider focusable and handles the left and right arrow keys. It doesn't add any slider semantics, so the plugin does:

- `role="slider"`, `aria-valuemin="0"`, `aria-valuemax="100"` and `aria-orientation` on the element
- an accessible name from `aria_label`
- `aria-valuenow`, set from `start` in the HTML and kept in step with the divider by a small inline script that listens for the component's `slide` event
- alt text on both images from `alt_before` and `alt_after`

The component handles arrow keys in both orientations as left and right only, and it has no visible text labels. Write alt text that says what each image shows. If you set `inject: false` and `aria_sync: false`, `aria-valuenow` stays at the starting value. This hasn't been tested with a screen reader.

## Interaction

- Drag the divider, or click anywhere on the image to jump there
- Focus the slider and use the arrow keys
- Touch and mouse are supported

The component also supports hover-to-slide (`hover`) and handle-only dragging (`handle`), and lets you replace the handle with a `slot="handle"` element. The plugin doesn't pass these through yet. Overlay labels and `srcset` aren't supported.

## How it works

The tag renders an `<img-comparison-slider>` element with two images. After each page renders, the plugin looks for that element (with or without attributes) and adds the script, the stylesheet and the ARIA script to the `<head>` once.

## Requirements

- Jekyll >= 3.9
- Ruby >= 3.0
- Modern browser with Web Components support (all modern browsers)

## License

MIT — see [LICENSE.txt](LICENSE.txt).

The plugin wraps [img-comparison-slider](https://github.com/sneas/img-comparison-slider) by sneas, also licensed under MIT.
