# frozen_string_literal: true

require "cgi"

module Jekyll
  module BeforeAfter
    COMPONENT_VERSION = "7.8.2"
    DEFAULT_SCRIPT_URL = "https://unpkg.com/img-comparison-slider@#{COMPONENT_VERSION}/dist/index.js"
    DEFAULT_STYLE_URL = "https://unpkg.com/img-comparison-slider@#{COMPONENT_VERSION}/dist/styles.css"
    # sha384 of the files at the URLs above (img-comparison-slider 7.8.2).
    DEFAULT_SCRIPT_INTEGRITY = "sha384-c68xRjt7GB42rgPGgUu/Ks4w+AeRgR/cI9xt3K0YxBBt5yXJYE1VBq39ilNnpqEp"
    DEFAULT_STYLE_INTEGRITY = "sha384-TYCxyqTqCrHZ0yHG2B7VENYnxnIBGWt8GHLLkGegAYCw+1UkvUd0YpsVPrt+8//z"
    DEFAULT_ARIA_LABEL = "Before and after image comparison"

    # Reads the optional `before_after:` block of _config.yml.
    class Config
      def initialize(site)
        raw = site && site.config["before_after"]
        @raw = raw.is_a?(Hash) ? raw : {}
      end

      # Add the stylesheet and component script to pages that use a slider.
      def inject?
        @raw["inject"] != false
      end

      # Add the small script that keeps aria-valuenow in step with the slider.
      def aria_sync?
        @raw["aria_sync"] != false
      end

      def script_url
        @raw["script_url"] || DEFAULT_SCRIPT_URL
      end

      def style_url
        @raw["style_url"] || DEFAULT_STYLE_URL
      end

      # The built-in hashes only describe the built-in files, so a custom URL
      # gets an integrity value only if the site supplies one.
      def script_integrity
        @raw["script_integrity"] || (@raw["script_url"] ? nil : DEFAULT_SCRIPT_INTEGRITY)
      end

      def style_integrity
        @raw["style_integrity"] || (@raw["style_url"] ? nil : DEFAULT_STYLE_INTEGRITY)
      end
    end

    def self.escape(value)
      CGI.escapeHTML(value.to_s)
    end
  end
end
