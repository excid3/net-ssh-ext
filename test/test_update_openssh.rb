require 'minitest/autorun'
require 'digest'
require 'stringio'
require 'tmpdir'
require 'yaml'
load File.expand_path('../script/update-openssh', __dir__)

class TestUpdateOpenSSH < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
    File.write(File.join(@dir, 'a.c'), 'old a')
    File.write(File.join(@dir, 'b.h'), 'b')
    entries = { 'a.c' => 'old a', 'b.h' => 'b' }.map do |path, body|
      { 'path' => path, 'upstream_path' => path, 'tag' => 'V_1_0_P1', 'commit' => 'c1', 'sha256' => Digest::SHA256.hexdigest(body) }
    end
    File.write(File.join(@dir, 'UPSTREAM.yml'), { 'files' => entries }.to_yaml)
    @out = StringIO.new
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  def test_check_passes_when_upstream_matches
    assert_equal 0, check('a.c' => 'old a', 'b.h' => 'b')
    assert_match(/Up to date/, @out.string)
  end

  def test_check_fails_when_upstream_changed
    assert_equal 1, check('a.c' => 'new a', 'b.h' => 'b')
    assert_match(/a\.c: CHANGED at V_2_0_P1 \(we have V_1_0_P1\)/, @out.string)
    assert_match(%r{Run: script/update-openssh V_2_0_P1}, @out.string)
  end

  def test_check_fails_when_file_is_gone_upstream
    assert_equal 1, check('a.c' => 'old a')
    assert_match(/b\.h: MISSING at V_2_0_P1/, @out.string)
  end

  def test_check_and_verify_fail_on_local_edits
    File.write(File.join(@dir, 'b.h'), 'patched')
    assert_equal 1, check('a.c' => 'old a', 'b.h' => 'b')
    assert_equal 1, tool.verify
    assert_match(/b\.h: local copy differs/, @out.string)
  end

  private

  def tool
    @tool ||= UpdateOpenSSH.new(stdout: @out, vendor_dir: @dir)
  end

  def check(upstream)
    tool.define_singleton_method(:latest_release_tag) { 'V_2_0_P1' }
    tool.define_singleton_method(:resolve_tag) { |_tag| 'c2' }
    tool.define_singleton_method(:fetch) { |_commit, path| upstream[path] }
    tool.check
  end
end
