$LOAD_PATH.unshift File.expand_path('../lib', __dir__) unless ENV['NET_SSH_EXT_TEST_INSTALLED_GEM']
require 'minitest/autorun'
require 'net/ssh/ext'
