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

  # The home page's description is first-person PMN voice, not the sidebar tagline, and the graph
  # reads it from the page so {% seo %} (meta, og and its own WebSite entry) states the same thing.
  def test_website_description_comes_from_the_home_page
    website = graph_entry("WebSite")
    assert_match(/"description": \{\{ page\.description\b/, website)
    front_matter = File.read(File.join(ROOT, "index.md"), encoding: "UTF-8")[/\A---\n.*?\n---\n/m]
    assert_includes front_matter, "\ndescription: PMN is my notebook for essays, technical notes, books I’ve read and experiments.\n"
  end

  def test_person_description
    assert_includes HEAD, '"description": "I use PMN to publish essays and DevOps notes, record what I read and share experiments."'
  end

  # Only identity links that are verified as Panashe's: the personal site and GitHub.
  def test_person_same_as_is_site_and_github_only
    same_as = graph_entry("Person")[/"sameAs": \[(.*?)\]/m, 1].scan(/"([^"]+)"/).flatten
    assert_equal ["https://panashe.nz", "https://github.com/{{ site.github_username }}"], same_as
  end

  # The Blog entry's name matches the linked page's title, "Blog".
  def test_blog_name_matches_the_blog_page
    blog = graph_entry("Blog")
    assert_includes blog, '"name": "{{ site.title }} Blog"'
  end
end
