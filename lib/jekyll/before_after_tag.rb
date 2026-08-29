# frozen_string_literal: true

require "jekyll"

module Jekyll
  BEFORE_AFTER_ATTR_RE = /(\w+)\s*=\s*(?:"([^"]*)"|'([^']*)'|(\S+))/

  def self.parse_ba_attrs(markup)
    attrs = {}
    markup.scan(BEFORE_AFTER_ATTR_RE) do |key, double, single, bare|
      attrs[key] = double || single || bare
    end
    attrs
  end

  class BeforeAfterTag < Liquid::Tag
    def initialize(tag_name, markup, tokens)
      super
      @attributes = Jekyll.parse_ba_attrs(markup)
    end

    def render(context)
      before   = @attributes["before"]   || ""
      after    = @attributes["after"]    || ""
      orient   = @attributes["orientation"] || "horizontal"
      direction = orient == "vertical" ? ' direction="vertical"' : ""

      <<~HTML
        <img-comparison-slider#{direction}>
          <img slot="first" src="#{before}" alt="Before">
          <img slot="second" src="#{after}" alt="After">
        </img-comparison-slider>
      HTML
    end
  end
end

Liquid::Template.register_tag("before_after", Jekyll::BeforeAfterTag)
