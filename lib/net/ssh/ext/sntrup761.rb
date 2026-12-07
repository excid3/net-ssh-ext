require 'net/ssh/ext/net_ssh_ext'

module Net
  module SSH
    module Ext
      # Streamlined NTRU Prime sntrup761 from OpenSSH's vendored sntrup761.c.
      #
      #   key = Net::SSH::Ext::SNTRUP761::KeyPair.generate
      #   ciphertext, secret = Net::SSH::Ext::SNTRUP761.encapsulate(key.public_key)
      #   key.decapsulate(ciphertext) == secret # => true
      module SNTRUP761
        class KeyPair
          attr_reader :public_key, :secret_key

          def self.generate
            new(*SNTRUP761.keypair)
          end

          def initialize(public_key, secret_key)
            @public_key = public_key.b.freeze
            @secret_key = secret_key.b.freeze
          end

          def decapsulate(ciphertext)
            SNTRUP761.decapsulate(ciphertext, @secret_key)
          end

          def inspect
            "#<#{self.class.name}>"
          end
        end
      end
    end
  end
end
