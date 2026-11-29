# frozen_string_literal: true

require_relative "test_helper"

class TestBeforeAfterTag < Minitest::Test
  include BeforeAfterHelper

  def test_basic_horizontal_render
    html = render('before="/images/a.jpg" after="/images/b.jpg"')
    assert_includes html, "<img-comparison-slider "
    refute_includes html, "direction="
    assert_includes html, '<img slot="first" src="/images/a.jpg" alt="Before" loading="lazy">'
    assert_includes html, '<img slot="second" src="/images/b.jpg" alt="After" loading="lazy">'
  end

  def test_vertical_orientation
    html = render('before="/a.jpg" after="/b.jpg" orientation=vertical')
    assert_includes html, 'direction="vertical"'
    assert_includes html, 'aria-orientation="vertical"'
  end

  def test_quoted_orientation
    html = render('before="/a.jpg" after="/b.jpg" orientation="vertical"')
    assert_includes html, 'direction="vertical"'
  end

  def test_alt_text_defaults_and_custom
    html = render('before="/a.jpg" after="/b.jpg" alt_before="Facade in 2018" alt_after="Facade in 2024"')
    assert_includes html, 'alt="Facade in 2018"'
    assert_includes html, 'alt="Facade in 2024"'
    refute_includes html, 'alt="Before"'
  end

  def test_empty_alt_is_kept_for_decorative_images
    html = render('before="/a.jpg" after="/b.jpg" alt_before=""')
    assert_includes html, 'alt=""'
    assert_includes html, 'alt="After"'
  end

  def test_alt_text_is_escaped
    html = render(%q{before="/a.jpg" after="/b.jpg" alt_before='Say "hi" <b>'})
    assert_includes html, 'alt="Say &quot;hi&quot; &lt;b&gt;"'
  end

  def test_width_height_loading
    html = render('before="/a.jpg" after="/b.jpg" width=800 height=600 loading=eager')
    assert_equal 2, html.scan('width="800" height="600"').length
    assert_equal 2, html.scan('loading="eager"').length
    refute_includes html, 'loading="lazy"'
  end

  def test_width_height_omitted_by_default
    html = render('before="/a.jpg" after="/b.jpg"')
    refute_includes html, "width="
    refute_includes html, "height="
  end

  def test_attribute_values_are_escaped
    html = render(%q{before='/a" onerror="alert(1)' after="/b.jpg"})
    refute_includes html, '" onerror="'
    refute_includes html, "onerror=\""
    assert_equal 2, html.scan("<img ").length
  end

  def test_attribute_values_are_escaped_for_absolute_urls
    html = render(%q{before='https://x.test/a" onerror="alert(1)' after="/b.jpg"})
    refute_includes html, '" onerror="'
    assert_includes html, "&quot; onerror=&quot;alert(1)"
  end

  def test_aria_label_and_escaping
    html = render('before="/a.jpg" after="/b.jpg"')
    assert_includes html, 'aria-label="Before and after image comparison"'
    html = render(%q{before="/a.jpg" after="/b.jpg" aria_label='Kitchen "then" and now'})
    assert_includes html, 'aria-label="Kitchen &quot;then&quot; and now"'
  end

  def test_accessibility_attributes
    html = render('before="/a.jpg" after="/b.jpg"')
    assert_includes html, 'role="slider"'
    assert_includes html, 'aria-valuemin="0"'
    assert_includes html, 'aria-valuemax="100"'
    assert_includes html, 'aria-valuenow="50"'
    assert_includes html, 'aria-orientation="horizontal"'
  end

  def test_start_position
    html = render('before="/a.jpg" after="/b.jpg" start=30')
    assert_includes html, 'value="30"'
    assert_includes html, 'aria-valuenow="30"'
  end

  # Captures the tag's own Jekyll.logger.warn lines while rendering.
  def render_with_warnings(markup, vars = {})
    warnings = []
    html = Jekyll.logger.stub(:warn, ->(*args) { warnings << args.join(" ") }) { render(markup, vars) }
    [html, warnings.select { |w| w.start_with?("before_after:") }]
  end

  def test_invalid_start_warns_and_uses_default_position
    ['start=150', 'start="left"'].each do |start|
      html, warnings = render_with_warnings(%(before="/a.jpg" after="/b.jpg" #{start}))
      assert_includes html, "<img-comparison-slider"
      refute_includes html, " value="
      assert_includes html, 'aria-valuenow="50"'
      assert_equal 1, warnings.length
      assert_match(/start/, warnings.first)
    end
  end

  def test_missing_before_warns_and_renders_nothing
    html, warnings = render_with_warnings('after="/b.jpg"')
    assert_equal "", html
    assert_match(/`before` is missing/, warnings.first)
  end

  def test_missing_after_warns_and_renders_nothing
    html, warnings = render_with_warnings('before="/a.jpg"')
    assert_equal "", html
    assert_match(/`after` is missing/, warnings.first)
  end

  def test_bare_tag_warns_and_renders_nothing
    html, warnings = render_with_warnings("")
    assert_equal "", html
    refute_empty warnings
  end

  def test_empty_value_warns_and_renders_nothing
    ['before="" after="/b.jpg"', 'before="/a.jpg" after=""'].each do |markup|
      html, warnings = render_with_warnings(markup)
      assert_equal "", html
      assert_match(/is empty/, warnings.first)
    end
  end

  def test_unset_variable_warns_and_renders_nothing
    html, warnings = render_with_warnings('before=nothing after="/b.jpg"')
    assert_equal "", html
    assert_match(/"nothing" resolved to nothing/, warnings.first)
  end

  def test_variable_resolution
    html = render("before=page.before_image after={{ x }}",
                  { "page" => { "before_image" => "/img/a.jpg" }, "x" => "/img/b.jpg" })
    assert_includes html, 'src="/img/a.jpg"'
    assert_includes html, 'src="/img/b.jpg"'
  end

  def test_variable_with_filter
    html = render('before={{ name | prepend: "/img/" }} after="/b.jpg"', { "name" => "a.jpg" })
    assert_includes html, 'src="/img/a.jpg"'
  end

  def test_quoted_strings_stay_literal
    html = render(%q{before="page.before_image" after='{{ x }}'},
                  { "page" => { "before_image" => "/no.jpg" }, "x" => "/no2.jpg" })
    assert_includes html, 'src="page.before_image"'
    assert_includes html, 'src="{{ x }}"'
  end

  def test_variable_for_alt_text
    html = render('before="/a.jpg" after="/b.jpg" alt_before=page.title', { "page" => { "title" => "Old kitchen" } })
    assert_includes html, 'alt="Old kitchen"'
  end

  def test_baseurl_applied_to_site_relative_paths
    html = render('before="/images/a.jpg" after="/images/b.jpg"', {}, "baseurl" => "/blog")
    assert_includes html, 'src="/blog/images/a.jpg"'
    assert_includes html, 'src="/blog/images/b.jpg"'
  end

  def test_baseurl_applied_to_resolved_variables
    html = render("before=p after=p", { "p" => "/images/a.jpg" }, "baseurl" => "/blog")
    assert_includes html, 'src="/blog/images/a.jpg"'
  end

  def test_absolute_urls_untouched
    html = render('before="https://cdn.example.com/a.jpg" after="//cdn.example.com/b.jpg"', {}, "baseurl" => "/blog")
    assert_includes html, 'src="https://cdn.example.com/a.jpg"'
    assert_includes html, 'src="//cdn.example.com/b.jpg"'
  end

  def test_document_relative_paths_untouched
    html = render('before="a.jpg" after="data:image/png;base64,AAAA"', {}, "baseurl" => "/blog")
    assert_includes html, 'src="a.jpg"'
    assert_includes html, 'src="data:image/png;base64,AAAA"'
  end

  def test_ampersand_in_url_is_escaped_once
    html = render('before="/a.jpg?x=1&y=2" after="/b.jpg"')
    assert_includes html, 'src="/a.jpg?x=1&amp;y=2"'
  end
end
