# frozen_string_literal: true

# Least privilege for the Pages workflow (rationale in the workflow's comment).
require "minitest/autorun"
require "yaml"

class WorkflowPermissionsTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../.github/workflows/pages.yml", __dir__))

  def test_workflow_default_is_read_only
    assert_equal({ "contents" => "read" }, WORKFLOW["permissions"])
  end

  def test_build_job_is_read_only
    assert_equal({ "contents" => "read", "pages" => "read" }, WORKFLOW.dig("jobs", "build", "permissions"))
  end

  def test_deploy_job_holds_only_what_deploy_pages_needs
    assert_equal({ "pages" => "write", "id-token" => "write" }, WORKFLOW.dig("jobs", "deploy", "permissions"))
  end

  def test_checkout_does_not_persist_credentials
    checkouts = WORKFLOW["jobs"].values.flat_map { |job| job["steps"] }.select { |s| s["uses"].to_s.start_with?("actions/checkout@") }
    refute_empty checkouts
    checkouts.each { |s| assert_equal false, s.dig("with", "persist-credentials") }
  end
end
