begin
  # Precompiled gems hold one extension per Ruby ABI.
  require "net/ssh/ext/#{RUBY_VERSION[/\A\d+\.\d+/]}/net_ssh_ext"
rescue LoadError
  require 'net/ssh/ext/net_ssh_ext'
end
