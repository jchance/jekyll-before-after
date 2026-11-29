# frozen_string_literal: true

require "minitest/autorun"
require "minitest/mock"
require "tmpdir"
require "jekyll"
require_relative "../lib/jekyll-before-after"

Jekyll.logger.log_level = :error

module BeforeAfterHelper
  def make_site(config = {})
    defaults = {
      "quiet" => true,
      "source" => Dir.pwd,
      "destination" => File.join(Dir.tmpdir, "ba-test-site")
    }
    Jekyll::Site.new(Jekyll.configuration(defaults.merge(config)))
  end

  def render(markup, vars = {}, config = {})
    site = make_site(config)
    context = Liquid::Context.new(vars, {}, { site: site })
    Liquid::Template.parse("{% before_after #{markup} %}").render!(context)
  end

  Doc = Struct.new(:output, :site)

  def inject(html, config = {})
    doc = Doc.new(html, make_site(config))
    Jekyll::BeforeAfterScriptInjector.new.call(doc)
    doc.output
  end
end
