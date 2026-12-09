require "minitest/autorun"
require_relative "../lib/spinoff/version"

# Keeps Spinoff::VERSION, the changelog and the gemspec from drifting apart, so a release
# cannot ship under the previous version's number.
class VersionTest < Minitest::Test
  CHANGELOG = File.read(File.expand_path("../CHANGELOG.md", __dir__))

  def test_version_is_semver
    assert_match(/\A\d+\.\d+\.\d+\z/, Spinoff::VERSION)
  end

  def test_newest_release_heading_is_the_version_and_dated
    heading = CHANGELOG[/^## \[(\d+\.\d+\.\d+)\][^\n]*/]
    refute_nil heading, "CHANGELOG.md has no release heading"
    assert_equal "## [#{Spinoff::VERSION}]", heading[/^## \[[^\]]+\]/]
    assert_match(/ - \d{4}-\d{2}-\d{2}\z/, heading, "the release heading needs a date")
  end

  def test_unreleased_comes_first
    assert_operator CHANGELOG.index("## [Unreleased]"), :<, CHANGELOG.index("## [#{Spinoff::VERSION}]")
  end

  def test_gemspec_uses_the_version
    spec = Gem::Specification.load(File.expand_path("../spinoff.gemspec", __dir__))
    assert_equal Spinoff::VERSION, spec.version.to_s
  end
end
