require 'bundler/gem_tasks'
require 'rake/extensiontask'
require 'rake/testtask'

NATIVE_PLATFORMS = %w[
  x86_64-linux-gnu aarch64-linux-gnu x86_64-linux-musl aarch64-linux-musl x86_64-darwin arm64-darwin x64-mingw-ucrt
].freeze
NATIVE_RUBIES = ['~> 3.3', '~> 4.0.0'].freeze
VENDORED_NOTICES = 'VENDORED-NOTICES.txt'.freeze

Rake::ExtensionTask.new('net_ssh_ext') do |ext|
  ext.ext_dir = 'ext/net_ssh_ext'
  ext.lib_dir = 'lib/net/ssh/ext'
  ext.gem_spec = Gem::Specification.load('net-ssh-ext.gemspec')
  ext.cross_compile = true
  ext.cross_platform = NATIVE_PLATFORMS
  ext.cross_compiling do |spec|
    spec.files.reject! { |file| file.start_with?('ext/') && file !~ /LICENCE/ }
    spec.files << VENDORED_NOTICES
  end
end

# Native gems ship no sources, so they carry the licence headers of the code compiled into them.
file VENDORED_NOTICES => FileList['ext/net_ssh_ext/vendor/openssh/**/*.{c,h}'].exclude(%r{/regress/}) do |t|
  File.binwrite(t.name, t.prerequisites.map { |path| "#{File.basename(path)}:\n\n#{File.binread(path)[/\A.*?(?=^#)/m]}" }.join("\n"))
end

namespace :native do
  NATIVE_PLATFORMS.each do |platform|
    desc "Build the #{platform} gem in a rake-compiler-dock container"
    task "dock:#{platform}" do
      require 'rake_compiler_dock'
      rubies = RakeCompilerDock.ruby_cc_version(*NATIVE_RUBIES)
      RakeCompilerDock.sh "rake native:#{platform} gem RUBY_CC_VERSION=#{rubies}", platform: platform
    end
  end
end

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.test_files = FileList['test/**/test_*.rb']
end

namespace :vendor do
  desc 'Compare vendored OpenSSH files with the latest OpenSSH release'
  task :check do
    sh 'script/update-openssh', '--check'
  end

  desc 'Verify vendored OpenSSH files against UPSTREAM.yml checksums'
  task :verify do
    sh 'script/update-openssh', '--verify'
  end
end

task test: :compile
task default: %i[vendor:verify test]

namespace :cert do
  desc 'Update public cert from private - only run if public is expired'
  task :update_public_when_expired do
    require 'openssl'
    require 'time'
    raw = File.read 'net-ssh-public_cert.pem'
    certificate = OpenSSL::X509::Certificate.new raw
    raise "Not yet expired: #{certificate.not_after}" unless certificate.not_after < Time.now

    sh 'gem cert --build netssh@solutious.com --days 365*5 --private-key /mnt/gem/net-ssh-private_key.pem'
    sh 'mv gem-public_cert.pem net-ssh-public_cert.pem'
    sh 'gem cert --add net-ssh-public_cert.pem'
  end
end

VERSION_FILE = 'lib/net/ssh/ext/version.rb'.freeze

# Sets the version in VERSION_FILE and turns the "=== Unreleased" section of CHANGES.txt into its release entry.
def change_version
  source = File.read(VERSION_FILE)
  current = source[/VERSION = '(\d+\.\d+\.\d+)'/, 1] or raise "No VERSION in #{VERSION_FILE}"
  new_version = yield(*current.split('.').map(&:to_i)).join('.')

  changes = File.read('CHANGES.txt')
  raise "CHANGES.txt has no '=== Unreleased' section" unless changes.start_with?("=== Unreleased\n")

  File.write(VERSION_FILE, source.sub("'#{current}'", "'#{new_version}'"))
  File.write('CHANGES.txt', changes.sub('=== Unreleased', "=== #{new_version} / #{Time.now.utc.strftime('%d %b %Y')}"))
  puts "#{current} => #{new_version}"
end

namespace :vbump do
  desc 'Patch release'
  task :final do
    change_version { |major, minor, tiny| [major, minor, tiny + 1] }
  end

  desc 'Minor release'
  task :minor do
    change_version { |major, minor, _tiny| [major, minor + 1, 0] }
  end
end
