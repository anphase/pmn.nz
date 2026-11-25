# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require "fileutils"
require_relative "../scripts/check-seo"

class CheckSeoTest < Minitest::Test
  LLMS_OK = "# PMN\n\n> Notes.\n\n## Pages\n\n- [Blog](https://pmn.nz/blog/)\n"
  HOME_OK = '<a href="/about/">About</a><a href="/contact/">Contact</a><section class="home-faq"><h2>What is PMN?</h2><p>a</p><h2>Who writes it?</h2><p>b</p></section>'

  def page(title: "T", desc: true, canon: "https://pmn.nz/a/", og: true, extra: "", body: "<h1>T</h1>")
    head = +"<title>#{title}</title>"
    head << '<meta name="description" content="d">' if desc
    head << %(<link rel="canonical" href="#{canon}">) if canon
    head << '<meta property="og:title" content="T"><meta property="og:url" content="https://pmn.nz/a/"><meta property="og:description" content="d">' if og
    "<html><head>#{head}#{extra}</head><body>#{body}</body></html>"
  end

  def build(files, sitemap: ["https://pmn.nz/a/"], robots: "Sitemap: https://pmn.nz/sitemap.xml\n")
    Dir.mktmpdir do |dir|
      files.each do |f, html|
        FileUtils.mkdir_p(File.dirname(File.join(dir, f)))
        File.write(File.join(dir, f), html)
      end
      unless files.key?("index.html")
        File.write(File.join(dir, "index.html"), page(title: "Home", canon: "https://pmn.nz/", body: "<h1>T</h1>#{HOME_OK}"))
        File.write(File.join(dir, "llms.txt"), LLMS_OK)
      end
      File.write(File.join(dir, "sitemap.xml"), sitemap.map { |u| "<url><loc>#{u}</loc></url>" }.join)
      File.write(File.join(dir, "robots.txt"), robots) if robots
      Dir.mktmpdir { |root| return SeoCheck.run(dir, root: root) }
    end
  end

  def test_clean_build_passes
    assert_empty build({ "a/index.html" => page })
  end

  def test_missing_description_fails
    assert_match(/a\/index.html: no meta description/, build({ "a/index.html" => page(desc: false) }).join)
  end

  def test_duplicate_title_fails
    errs = build({ "a/index.html" => page, "b/index.html" => page }, sitemap: [])
    assert_match(/duplicate title/, errs.join)
  end

  def test_exactly_one_h1
    assert_match(/a\/index.html: 0 <h1>/, build({ "a/index.html" => page(body: "<h2>x</h2>") }).join)
    assert_match(/a\/index.html: 2 <h1>/, build({ "a/index.html" => page(body: "<h1>a</h1><h1 class=x>b</h1>") }).join)
  end

  def test_canonical_off_origin_fails
    assert_match(/not on https:\/\/pmn.nz/, build({ "a/index.html" => page(canon: "https://example.com/a/") }).join)
  end

  def test_missing_og_fails
    errs = build({ "a/index.html" => page(og: false) }).join
    assert_match(/no og:title/, errs)
    assert_match(/no og:url/, errs)
    assert_match(/no og:description/, errs)
  end

  def test_sitemap_listing_404_stub_and_unknown
    stub = '<meta http-equiv="refresh" content="0; url=/a/">'
    errs = build({ "a/index.html" => page, "404.html" => page(title: "404", canon: "https://pmn.nz/404.html"),
                   "old/index.html" => stub },
                 sitemap: ["https://pmn.nz/404.html", "https://pmn.nz/old/", "https://pmn.nz/gone/"]).join
    assert_match(/lists the 404 page/, errs)
    assert_match(/redirect stub/, errs)
    assert_match(/not in the build/, errs)
  end

  def test_robots_must_point_at_sitemap
    assert_match(/robots.txt does not point/, build({ "a/index.html" => page }, robots: "User-agent: *\n").join)
  end

  def test_post_with_image_needs_og_image_and_large_card
    Dir.mktmpdir do |root|
      FileUtils.mkdir_p(File.join(root, "_posts"))
      File.write(File.join(root, "_posts/2020-01-01-x.md"), "---\ntitle: T\nimage: /i.png\n---\n")
      Dir.mktmpdir do |dir|
        FileUtils.mkdir_p(File.join(dir, "blog/x"))
        File.write(File.join(dir, "blog/x/index.html"), page(extra: '<meta name="twitter:card" content="summary">'))
        File.write(File.join(dir, "sitemap.xml"), "")
        File.write(File.join(dir, "robots.txt"), "Sitemap: https://pmn.nz/sitemap.xml")
        errs = SeoCheck.run(dir, root: root).join
        assert_match(/no og:image/, errs)
        assert_match(/summary_large_image/, errs)
      end
    end
  end


  def home(body, llms: LLMS_OK)
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "index.html"), page(canon: "https://pmn.nz/", body: "<h1>T</h1>#{body}"))
      File.write(File.join(dir, "sitemap.xml"), "")
      File.write(File.join(dir, "robots.txt"), "Sitemap: https://pmn.nz/sitemap.xml")
      File.write(File.join(dir, "llms.txt"), llms) if llms
      Dir.mktmpdir { |root| return SeoCheck.run(dir, root: root).join }
    end
  end

  def test_home_with_about_contact_faq_and_llms_passes
    assert_empty home(HOME_OK)
  end

  def test_home_needs_about_contact_and_two_questions
    errs = home('<section class="home-faq"><h2>One?</h2></section>')
    assert_match(/home: no link to an about page/, errs)
    assert_match(/home: no link to a contact page/, errs)
    assert_match(/home: 1 question heading/, errs)
  end

  def test_home_needs_llms_txt_with_h1
    assert_match(/llms.txt missing/, home(HOME_OK, llms: nil))
    assert_match(/llms.txt has no H1/, home(HOME_OK, llms: "no heading"))
  end

  def test_llms_txt_needs_an_h2_section
    assert_match(/no H2/, home(HOME_OK, llms: "# PMN\n\n- [Blog](https://pmn.nz/blog/)\n"))
  end

  def test_home_links_must_be_real_routes_and_visible
    errs = home('<a href="/blog/about-me/">x</a><a href="/blog/contact-us">y</a><section class="home-faq"><!-- <h2>A?</h2><h2>B?</h2> --></section><!-- <a href="/about/">a</a> -->')
    assert_match(/no link to an about page/, errs)
    assert_match(/no link to a contact page/, errs)
    assert_match(/0 question heading/, errs)
  end

  def test_href_must_be_the_real_attribute
    errs = home('<a data-href="/about/">a</a><a data-href="/contact/">c</a><h2>A?</h2><h2>B?</h2>')
    assert_match(/no link to an about page/, errs)
    assert_match(/no link to a contact page/, errs)
    assert_empty home(HOME_OK.gsub('href=', 'href = '))
  end

  def test_questions_count_only_inside_the_faq
    posts = '<h3><a href="/p/">Why?</a></h3><h3><a href="/q/">How?</a></h3>'
    assert_match(/0 question heading/, home('<a href="/about/">A</a><a href="/contact/">C</a>' + posts))
    assert_empty home(HOME_OK + posts)
  end

  def test_llms_txt_needs_a_link_entry
    assert_match(/no link entries/, home(HOME_OK, llms: "# PMN\n\n## Pages\n"))
  end

  def test_mailto_counts_as_contact
    assert_empty home(HOME_OK.sub('<a href="/contact/">Contact</a>', '<a href="mailto:a@b.c">m</a>'))
  end

  def test_missing_home_is_reported
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "sitemap.xml"), "")
      File.write(File.join(dir, "robots.txt"), "Sitemap: https://pmn.nz/sitemap.xml")
      errs = SeoCheck.home_errors(dir, {}).join
      assert_match(/index.html missing/, errs)
      assert_match(/llms.txt missing/, errs)
    end
  end
end
