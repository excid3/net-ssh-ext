require 'bundler/gem_tasks'
require 'rake/extensiontask'
require 'rake/testtask'

Rake::ExtensionTask.new('net_ssh_ext') do |ext|
  ext.ext_dir = 'ext/net_ssh_ext'
  ext.lib_dir = 'lib/net/ssh/ext'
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
