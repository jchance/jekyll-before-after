# frozen_string_literal: true

require "jekyll"
require_relative "before_after_config"

module Jekyll
  # key=value pairs: "double", 'single', {{ liquid }} or a bare word/variable.
  BEFORE_AFTER_ATTR_RE = /([A-Za-z_]\w*)\s*=\s*(?:"([^"]*)"|'([^']*)'|\{\{(.*?)\}\}|(\S+))/m.freeze

  # Returns { "key" => [text, kind] } where kind is :literal (quoted) or
  # :variable (bare or {{ }}, resolved against the Liquid context at render).
  def self.parse_ba_attrs(markup)
    attrs = {}
    markup.scan(BEFORE_AFTER_ATTR_RE) do |key, double, single, braces, bare|
      attrs[key] =
        if double || single
          [double || single, :literal]
        else
          [(braces || bare).strip, :variable]
        end
    end
    attrs
  end

  class BeforeAfterTag < Liquid::Tag
    # Options whose bare values may be plain words (orientation=vertical)
    # rather than variable names.
    WORD_OPTIONS = %w[orientation loading start width height].freeze
    ABSOLUTE_URL_RE = %r{\A(?:[a-zA-Z][a-zA-Z0-9+.-]*:|//)}.freeze

    def initialize(tag_name, markup, parse_context)
      super
      @parse_context = parse_context
      @attributes = Jekyll.parse_ba_attrs(markup)
      %w[before after].each do |name|
        value, kind = @attributes[name]
        if value.nil? || (kind == :literal && value.strip.empty?)
          raise Liquid::SyntaxError, "before_after: `#{name}` is required and must not be empty " \
                                     "(e.g. {% before_after before=\"/a.jpg\" after=\"/b.jpg\" %})"
        end
      end
    end

    def render(context)
      before = image_url(context, "before")
      after  = image_url(context, "after")
      vertical = value(context, "orientation") == "vertical"
      start = start_position(context)
      esc = Jekyll::BeforeAfter.method(:escape)

      attrs = []
      attrs << 'direction="vertical"' if vertical
      attrs << %(value="#{esc.call(start)}") if start_given?
      attrs << 'role="slider"'
      attrs << %(aria-label="#{esc.call(value(context, "aria_label") || Jekyll::BeforeAfter::DEFAULT_ARIA_LABEL)}")
      attrs << 'aria-valuemin="0"' << 'aria-valuemax="100"'
      attrs << %(aria-valuenow="#{esc.call(start || 50)}")
      attrs << %(aria-orientation="#{vertical ? "vertical" : "horizontal"}")

      size = ""
      %w[width height].each do |dim|
        v = value(context, dim)
        size += %( #{dim}="#{esc.call(v)}") unless v.nil? || v.empty?
      end
      loading = value(context, "loading")
      loading = "lazy" if loading.nil? || loading.empty?

      <<~HTML
        <img-comparison-slider #{attrs.join(" ")}>
          <img slot="first" src="#{esc.call(before)}" alt="#{esc.call(alt(context, "alt_before", "Before"))}"#{size} loading="#{esc.call(loading)}">
          <img slot="second" src="#{esc.call(after)}" alt="#{esc.call(alt(context, "alt_after", "After"))}"#{size} loading="#{esc.call(loading)}">
        </img-comparison-slider>
      HTML
    end

    private

    def start_given?
      @attributes.key?("start")
    end

    def start_position(context)
      return nil unless start_given?

      raw = value(context, "start").to_s.strip
      number = Float(raw, exception: false)
      unless number && number >= 0 && number <= 100
        raise Liquid::SyntaxError, "before_after: `start` must be a number from 0 to 100, got #{raw.inspect}"
      end

      number == number.to_i ? number.to_i : number
    end

    def alt(context, key, default)
      v = value(context, key)
      v.nil? ? default : v
    end

    # Resolved string for an option, or nil if it was not given (or unset).
    def value(context, key)
      text, kind = @attributes[key]
      return nil if text.nil?
      return text if kind == :literal

      resolved = Liquid::Variable.new(text, @parse_context).render(context)
      resolved = resolved.to_s unless resolved.nil?
      if (resolved.nil? || resolved.empty?) && WORD_OPTIONS.include?(key) && text.match?(/\A\w+\z/)
        return text
      end

      resolved
    end

    def image_url(context, key)
      raw = value(context, key).to_s.strip
      if raw.empty?
        raise Liquid::SyntaxError, "before_after: `#{key}` is empty (#{@attributes[key][0].inspect} resolved to nothing)"
      end

      return raw unless raw.start_with?("/") && !raw.start_with?("//")

      site = context.registers[:site]
      return raw unless site

      Jekyll::BeforeAfterTag::Url.new(context).relative_url(raw)
    end

    # Reuses Jekyll's own relative_url filter so baseurl handling matches
    # the rest of the site.
    class Url
      include Jekyll::Filters::URLFilters

      def initialize(context)
        @context = context
      end
    end
  end
end

Liquid::Template.register_tag("before_after", Jekyll::BeforeAfterTag)
