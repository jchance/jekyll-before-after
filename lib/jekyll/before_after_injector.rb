# frozen_string_literal: true

require "jekyll"
require_relative "before_after_config"

module Jekyll
  # Adds the img-comparison-slider assets and the ARIA sync script to rendered
  # pages that contain a slider.
  class BeforeAfterScriptInjector
    MARKER = "<!-- img-comparison-slider-injected -->"
    # Matches the opening tag whatever its attributes (e.g. direction="vertical").
    SLIDER_RE = %r{<img-comparison-slider[\s/>]}.freeze

    # The component sets tabindex and arrow-key handling but no slider
    # semantics. This mirrors its position into aria-valuenow. The component
    # fires a non-bubbling "slide" event, so listen in the capture phase.
    ARIA_SCRIPT = <<~JS
      (function () {
        var sel = 'img-comparison-slider';
        function sync(el) {
          var v = Number(el.value);
          if (isFinite(v)) el.setAttribute('aria-valuenow', String(Math.round(v)));
        }
        document.addEventListener('slide', function (e) {
          if (e.target && e.target.matches && e.target.matches(sel)) sync(e.target);
        }, true);
        function init() {
          var ready = window.customElements ? customElements.whenDefined(sel) : Promise.resolve();
          ready.then(function () {
            Array.prototype.forEach.call(document.querySelectorAll(sel), sync);
          });
        }
        if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
        else init();
      })();
    JS

    def call(doc)
      output = doc.output
      return if output.nil? || !output.match?(SLIDER_RE)
      return if output.include?(MARKER)

      config = Jekyll::BeforeAfter::Config.new(doc.site)
      html = build(config)
      return if html.empty?

      doc.output = output.sub("</head>") { "#{MARKER}\n#{html}</head>" } if output.include?("</head>")
    end

    private

    def build(config)
      html = +""
      if config.inject?
        html << "<script type=\"module\" src=\"#{esc(config.script_url)}\"#{sri(config.script_integrity)}></script>\n"
        html << "<link rel=\"stylesheet\" href=\"#{esc(config.style_url)}\"#{sri(config.style_integrity)}>\n"
      end
      html << "<script>\n#{ARIA_SCRIPT}</script>\n" if config.aria_sync?
      html
    end

    def sri(integrity)
      return "" if integrity.nil? || integrity.to_s.empty?

      " integrity=\"#{esc(integrity)}\" crossorigin=\"anonymous\""
    end

    def esc(value)
      Jekyll::BeforeAfter.escape(value)
    end
  end

  Jekyll::Hooks.register :pages, :post_render do |doc|
    Jekyll::BeforeAfterScriptInjector.new.call(doc)
  end

  Jekyll::Hooks.register :documents, :post_render do |doc|
    Jekyll::BeforeAfterScriptInjector.new.call(doc)
  end
end
