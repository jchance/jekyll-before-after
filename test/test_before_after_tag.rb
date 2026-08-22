# frozen_string_literal: true

require "minitest/autorun"
require "jekyll"
require_relative "../lib/jekyll/before_after_tag"

class TestBeforeAfterTag < Minitest::Test
  def setup
    @site = Jekyll::Site.new(Jekyll::Configuration.from({}))
    @context = Liquid::Context.new({}, {}, { site: @site })
  end

  def render(markup)
    Liquid::Template.parse("{% before_after #{markup} %}").render(@context)
  end

  def test_basic_horizontal_render
    html = render('before="/images/a.jpg" after="/images/b.jpg"')
    assert_includes html, 'class="before-after"'
    assert_includes html, 'data-orientation="horizontal"'
    assert_includes html, 'data-start="50"'
    assert_includes html, 'src="/images/a.jpg"'
    assert_includes html, 'src="/images/b.jpg"'
  end

  def test_vertical_orientation
    html = render('before="/a.jpg" after="/b.jpg" orientation=vertical')
    assert_includes html, 'data-orientation="vertical"'
  end

  def test_custom_start
    html = render('before="/a.jpg" after="/b.jpg" start=30')
    assert_includes html, 'data-start="30"'
    assert_includes html, 'aria-valuenow="30"'
  end

  def test_labels_render
    html = render('before="/a.jpg" after="/b.jpg" before_label="2018" after_label="2024"')
    assert_includes html, '>2018<'
    assert_includes html, '>2024<'
    assert_includes html, 'before-after__label--before'
    assert_includes html, 'before-after__label--after'
  end

  def test_missing_labels_omitted
    html = render('before="/a.jpg" after="/b.jpg" before_label="" after_label=""')
    refute_includes html, 'before-after__label'
  end

  def test_srcset_renders_picture
    html = render('before="/a.jpg" after="/b.jpg" srcset_before="/a-320.jpg 320w, /a-640.jpg 640w"')
    assert_includes html, '<picture>'
    assert_includes html, 'srcset="/a-320.jpg 320w, /a-640.jpg 640w"'
  end

  def test_alt_text
    html = render('before="/a.jpg" after="/b.jpg" alt_before="Before shot" alt_after="After shot"')
    assert_includes html, 'alt="Before shot"'
    assert_includes html, 'alt="After shot"'
  end

  def test_script_deduped
    template = Liquid::Template.parse(
      "{% before_after before='/a.jpg' after='/b.jpg' %}" \
      "{% before_after before='/c.jpg' after='/d.jpg' %}"
    )
    html = template.render(@context)
    assert_equal 1, html.scan("<script>").length
  end

  def test_accessibility_attributes
    html = render('before="/a.jpg" after="/b.jpg"')
    assert_includes html, 'role="slider"'
    assert_includes html, 'aria-valuemin="0"'
    assert_includes html, 'aria-valuemax="100"'
    assert_includes html, 'tabindex="0"'
  end
end
