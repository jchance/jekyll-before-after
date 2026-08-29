# frozen_string_literal: true

require "jekyll/before_after_tag"

module Jekyll
  class BeforeAfterScriptInjector
    def call(doc)
      return if doc.output.nil? || !doc.output.include?("<img-comparison-slider>")
      return if doc.output.include?("<!-- img-comparison-slider-injected -->")

      script = <<~HTML
        <!-- img-comparison-slider-injected -->
        <script type="module" src="https://unpkg.com/img-comparison-slider@7/dist/index.js"></script>
        <link rel="stylesheet" href="https://unpkg.com/img-comparison-slider@7/dist/styles.css">
      HTML

      doc.output.sub!("</head>", "#{script}</head>")
    end
  end

  Jekyll::Hooks.register :pages, :post_render do |doc|
    Jekyll::BeforeAfterScriptInjector.new.call(doc)
  end

  Jekyll::Hooks.register :documents, :post_render do |doc|
    Jekyll::BeforeAfterScriptInjector.new.call(doc)
  end
end
