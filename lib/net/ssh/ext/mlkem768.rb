require 'net/ssh/ext/net_ssh_ext'

module Net
  module SSH
    module Ext
      # ML-KEM-768 (FIPS 203) from OpenSSH's vendored libcrux.
      #
      #   key = Net::SSH::Ext::MLKEM768::KeyPair.generate
      #   ciphertext, secret = Net::SSH::Ext::MLKEM768.encapsulate(key.public_key)
      #   key.decapsulate(ciphertext) == secret # => true
      module MLKEM768
        class KeyPair
          attr_reader :public_key, :secret_key

          def self.generate
            new(*MLKEM768.keypair)
          end

          def self.from_seed(seed)
            new(*MLKEM768.keypair_from_seed(seed))
          end

          def initialize(public_key, secret_key)
            @public_key = public_key.b.freeze
            @secret_key = secret_key.b.freeze
          end

          def decapsulate(ciphertext)
            MLKEM768.decapsulate(ciphertext, @secret_key)
          end

          def inspect
            "#<#{self.class.name}>"
          end
        end
      end
    end
  end
end
