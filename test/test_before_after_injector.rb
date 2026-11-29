# frozen_string_literal: true

require_relative "test_helper"

class TestBeforeAfterInjector < Minitest::Test
  include BeforeAfterHelper

  TAG = "<img-comparison-slider></img-comparison-slider>"

  def page(body)
    "<html><head><title>t</title></head><body>#{body}</body></html>"
  end

  def test_injects_for_horizontal_slider
    out = inject(page(TAG))
    assert_includes out, 'src="https://unpkg.com/img-comparison-slider@7.8.2/dist/index.js"'
  end

  def test_injects_for_vertical_only_page
    out = inject(page('<img-comparison-slider direction="vertical">x</img-comparison-slider>'))
    assert_includes out, "img-comparison-slider@7.8.2/dist/index.js"
    assert_includes out, "img-comparison-slider@7.8.2/dist/styles.css"
  end

  def test_injects_for_tag_output_with_any_attributes
    html = render('before="/a.jpg" after="/b.jpg" orientation=vertical')
    assert_includes inject(page(html)), "dist/index.js"
  end

  def test_does_not_match_other_tags_or_text
    out = inject(page("<img-comparison-slider-fake></img-comparison-slider-fake><p>img-comparison-slider</p>"))
    refute_includes out, "unpkg.com"
  end

  def test_no_injection_without_slider
    out = inject(page("<p>hello</p>"))
    refute_includes out, "unpkg.com"
    refute_includes out, "<script"
  end

  def test_injected_once_for_many_sliders_and_on_reinjection
    html = page(render('before="/a.jpg" after="/b.jpg"') +
                render('before="/c.jpg" after="/d.jpg" orientation=vertical'))
    out = inject(html)
    assert_equal 1, out.scan("dist/index.js").length
    assert_equal 1, out.scan("dist/styles.css").length
    assert_equal 1, out.scan("<script>").length
    again = Doc.new(out, make_site)
    Jekyll::BeforeAfterScriptInjector.new.call(again)
    assert_equal out, again.output
  end

  def test_integrity_and_crossorigin_on_defaults
    out = inject(page(TAG))
    assert_match(%r{index\.js" integrity="sha384-[A-Za-z0-9+/=]{64}" crossorigin="anonymous"}, out)
    assert_match(%r{styles\.css" integrity="sha384-[A-Za-z0-9+/=]{64}" crossorigin="anonymous"}, out)
    assert_includes out, Jekyll::BeforeAfter::DEFAULT_SCRIPT_INTEGRITY
    assert_includes out, Jekyll::BeforeAfter::DEFAULT_STYLE_INTEGRITY
  end

  def test_aria_sync_script_listens_for_slide_event
    out = inject(page(TAG))
    assert_includes out, "'slide'"
    assert_includes out, "aria-valuenow"
  end

  def test_custom_urls_drop_default_integrity
    out = inject(page(TAG), "before_after" => { "script_url" => "/assets/ics.js", "style_url" => "/assets/ics.css" })
    assert_includes out, 'src="/assets/ics.js"'
    assert_includes out, 'href="/assets/ics.css"'
    refute_includes out, "unpkg.com"
    refute_includes out, "integrity="
  end

  def test_custom_urls_with_own_integrity
    out = inject(page(TAG), "before_after" => { "script_url" => "https://x.test/a.js", "script_integrity" => "sha384-abc" })
    assert_includes out, 'src="https://x.test/a.js" integrity="sha384-abc" crossorigin="anonymous"'
  end

  def test_inject_false_skips_assets_but_keeps_aria_sync
    out = inject(page(TAG), "before_after" => { "inject" => false })
    refute_includes out, "unpkg.com"
    refute_includes out, "<link"
    assert_includes out, "aria-valuenow"
  end

  def test_aria_sync_can_be_disabled
    out = inject(page(TAG), "before_after" => { "inject" => false, "aria_sync" => false })
    assert_equal page(TAG), out
  end

  def test_config_values_are_escaped
    out = inject(page(TAG), "before_after" => { "script_url" => '/a.js" onload="x' })
    refute_includes out, '" onload="'
  end

  def test_generator_removed
    refute defined?(Jekyll::BeforeAfterGenerator)
    refute make_site.tap(&:reset).tap(&:read).tap { |s| s.generators.each { |g| g.generate(s) } }.data.key?("before_after_css")
  end
end
