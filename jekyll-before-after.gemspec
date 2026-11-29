# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "jekyll-before-after"
  spec.version       = "1.1.0"
  spec.authors       = ["Jason Chance"]
  spec.email         = ["jason@jasonchance.com"]

  spec.summary       = "Jekyll plugin providing a before_after Liquid tag for drag-to-reveal image comparison sliders."
  spec.description   = "A Jekyll plugin that provides a {% before_after %} Liquid tag for drag-to-reveal image comparisons, built on the img-comparison-slider web component (loaded from a CDN with Subresource Integrity, or self-hosted). Supports horizontal and vertical orientations, start position, alt text, ARIA slider attributes, and Liquid variables and baseurl in image paths."
  spec.homepage      = "https://jasonchance.com/projects/jekyll-before-after/"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.0"

  spec.files = Dir["lib/**/*", "*.md", "*.txt", "*.gemspec"]
  spec.require_paths = ["lib"]

  spec.add_runtime_dependency "jekyll", ">= 3.9", "< 5.0"
end
