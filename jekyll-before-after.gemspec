# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "jekyll-before-after"
  spec.version       = "1.0.0"
  spec.authors       = ["Jason Chance"]
  spec.email         = ["jason@jasonchance.com"]

  spec.summary       = "Jekyll plugin providing a before_after Liquid tag for drag-to-reveal image comparison sliders."
  spec.description   = "A Jekyll plugin that provides a {% before_after %} Liquid tag for rendering a polished, accessible drag-to-reveal image comparison slider. Supports horizontal and vertical orientations, configurable start position, overlay labels, responsive images, keyboard navigation, and full CSS custom property theming. Pure vanilla JS, no external dependencies, GitHub Pages compatible."
  spec.homepage      = "https://jasonchance.com/projects/jekyll-before-after/"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7"

  spec.files = Dir["lib/**/*", "*.md", "*.txt", "*.gemspec", "_before-after.scss"]
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency "jekyll", ">= 3.9", "< 5.0"
end
