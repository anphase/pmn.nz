# frozen_string_literal: true

# The /fails/ ledger: one file per entry in _fails/. A drafted entry carries
# `published: false` and stays off the live site until the owner approves it.
require "minitest/autorun"
require "tmpdir"
require "yaml"
require "date"
require "cgi"
require "fileutils"

class FailsLedgerTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  FIELDS = %w[title when what cost cause revival].freeze

  def self.front_matter(path)
    YAML.safe_load(File.read(path).split(/^---\s*$/)[1], permitted_classes: [Date])
  end

  def self.entries
    @entries ||= Dir[File.join(ROOT, "_fails", "*.md")].sort.map do |path|
      [File.basename(path, ".md"), front_matter(path)]
    end.tap { |list| raise "expected at least one entry in _fails/" if list.empty? }
  end

  # ci-local.sh passes its production build as SITE_DIR, so only the preview build runs here.
  def self.build(*flags)
    @builds ||= {}
    return ENV["SITE_DIR"] if flags.empty? && ENV["SITE_DIR"]

    @builds[flags] ||= begin
      dest = Dir.mktmpdir("fails-ledger")
      Minitest.after_run { FileUtils.rm_rf(dest) }
      env = { "JEKYLL_ENV" => "production", "BUNDLE_VERSION" => "system" }
      ok = system(env, "bundle", "exec", "jekyll", "build", "--quiet", "--destination", dest, *flags, chdir: ROOT)
      raise "jekyll build #{flags.join(' ')} failed" unless ok

      dest
    end
  end

  def fails_page(*flags)
    File.read(File.join(self.class.build(*flags), "fails", "index.html"))
  end

  def test_every_entry_fills_in_the_ledger_fields
    self.class.entries.each do |slug, data|
      FIELDS.each do |field|
        refute_empty data[field].to_s.strip, "_fails/#{slug}.md: #{field} is empty"
      end
      assert_includes [true, false], data["published"], "_fails/#{slug}.md: say published: false (draft) or true (approved)"
    end
  end

  def test_drafts_stay_off_the_live_page_and_approved_entries_show
    page = fails_page
    self.class.entries.each do |slug, data|
      if data["published"]
        assert_includes page, %(id="#{slug}"), "approved #{slug} missing from /fails/"
      else
        refute_includes page, %(id="#{slug}"), "draft #{slug} leaked onto the live /fails/"
      end
    end
  end

  def test_preview_build_renders_every_field_of_every_entry
    page = fails_page("--unpublished")
    self.class.entries.each do |slug, data|
      section = page[/<h2 id="#{Regexp.escape(slug)}">.*?(?=<h2 |\z)/m]
      refute_nil section, "#{slug} not rendered in the preview build"
      { "When:" => "when", "What:" => "what", "Cost:" => "cost",
        "Why it died:" => "cause", "What would bring it back:" => "revival" }.each do |label, field|
        assert_includes section, "<strong>#{label}</strong> #{CGI.escapeHTML(data[field].to_s)}", "#{slug}: #{label} not rendered with its value"
      end
    end
  end

  def test_drafted_posts_stay_off_the_live_blog
    blog = Dir[File.join(self.class.build, "blog", "**", "index.html")].map { |f| File.read(f) }.join
    Dir[File.join(ROOT, "_drafts", "*.md")].each do |path|
      refute_includes blog, self.class.front_matter(path)["title"], "_drafts/#{File.basename(path)} published without approval"
    end
  end
end
