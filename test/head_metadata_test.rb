# frozen_string_literal: true

# Facts the <head> template states about the site's files and owner must be true.
require "minitest/autorun"

class HeadMetadataTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  HEAD = File.read(File.join(ROOT, "_includes/head.html"), encoding: "UTF-8")

  def graph_entry(type)
    HEAD[/"@type": "#{type}".*?\n      \}/m]
  end

  def png_size(path)
    File.binread(path, 24, 0)[16, 8].unpack("NN").join("x")
  end

  def test_icon_sizes_match_the_png
    tags = HEAD.scan(/<link\s[^>]*rel=["']apple-touch-icon[^>]*>/i)
    refute_empty tags
    tags.each do |tag|
      file = tag[/href=["']\{\{\s*'([^']+)'/, 1]
      assert_equal png_size(File.join(ROOT, file)), tag[/sizes=["']([^"']+)["']/, 1], tag
    end
  end

  def test_person_has_no_image
    person = graph_entry("Person")
    refute_nil person
    refute_match(/"image"/, person)
  end

  # The home page has no description override, so {% seo %} and the graph both use site.description.
  def test_website_description_comes_from_the_site
    website = graph_entry("WebSite")
    assert_match(/"description": \{\{ site\.description\b/, website)
    front_matter = File.read(File.join(ROOT, "index.md"), encoding: "UTF-8")[/\A---\n.*?\n---\n/m]
    refute_match(/^description:/, front_matter)
  end

  def test_person_description
    assert_includes HEAD, '"description": "I publish essays and technical notes on PMN alongside my reading notes and experiments."'
  end

  # The Blog entry's name matches the linked page's title, "Blog".
  def test_blog_name_matches_the_blog_page
    blog = graph_entry("Blog")
    assert_includes blog, '"name": "{{ site.title }} Blog"'
  end
end
