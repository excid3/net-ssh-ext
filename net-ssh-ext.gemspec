require_relative 'lib/net/ssh/ext/version'

Gem::Specification.new do |spec|
  spec.name = 'net-ssh-ext'
  spec.version = Net::SSH::Ext::VERSION
  spec.authors = ['Miklós Fazekas']
  spec.email = ['mfazekas@szemafor.com']

  if ENV['NET_SSH_BUILDGEM_SIGNED']
    spec.cert_chain = ['net-ssh-public_cert.pem']
    spec.signing_key = '/mnt/gem/net-ssh-private_key.pem'
  end

  spec.summary = 'Optional native extension for net-ssh: post-quantum and other crypto primitives from OpenSSH'
  spec.description = 'Native code that net-ssh uses when installed: ML-KEM-768 and sntrup761 for the ' \
                     'mlkem768x25519-sha256 and sntrup761x25519-sha512 key exchanges, built from unmodified ' \
                     'OpenSSH sources without OpenSSL.'
  spec.homepage = 'https://github.com/net-ssh/net-ssh-ext'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 2.6'
  spec.metadata = {
    'source_code_uri' => 'https://github.com/net-ssh/net-ssh-ext',
    'bug_tracker_uri' => 'https://github.com/net-ssh/net-ssh-ext/issues',
    'rubygems_mfa_required' => 'true'
  }

  spec.files = Dir['lib/**/*.rb', 'ext/**/*.{c,h,rb}', 'ext/**/vendor/openssh/{LICENCE,UPSTREAM.yml}', 'README.md', 'CHANGES.txt', 'LICENSE']
                 .reject { |f| f.include?('/regress/') }
  spec.extensions = ['ext/net_ssh_ext/extconf.rb']
  spec.require_paths = ['lib']

  spec.add_development_dependency 'minitest', '>= 5'
  spec.add_development_dependency 'rake', '>= 13'
  spec.add_development_dependency 'rake-compiler', '>= 1.2'
end
