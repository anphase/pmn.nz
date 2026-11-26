# frozen_string_literal: true

# Facts the <head> template states about the site's files and owner must be true.
require "minitest/autorun"

class HeadMetadataTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  HEAD = File.read(File.join(ROOT, "_includes/head.html"), encoding: "UTF-8")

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
    person = HEAD[/"@type": "Person".*?\n      \}/m]
    refute_nil person
    refute_match(/"image"/, person)
  end

  # The home page's {% seo %} WebSite entry reads page.description; the graph must match it.
  def test_website_description_comes_from_the_page
    website = HEAD[/"@type": "WebSite".*?\n      \}/m]
    assert_match(/"description": \{\{ page\.description\b/, website)
  end
end
