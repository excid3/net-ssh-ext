require 'test_helper'
require 'openssl'

class TestMLKEM768 < Minitest::Test
  StringLike = Struct.new(:to_str)
  MLKEM768 = Net::SSH::Ext::MLKEM768
  OPENSSH_KAT_SOURCE = File.expand_path('../ext/net_ssh_ext/vendor/openssh/regress/unittests/crypto/test_mlkem.c', __dir__)

  def test_sizes
    assert_equal [1184, 2400, 1088, 32],
                 [MLKEM768::PUBLIC_KEY_BYTES, MLKEM768::SECRET_KEY_BYTES, MLKEM768::CIPHERTEXT_BYTES, MLKEM768::SHARED_SECRET_BYTES]

    pk, sk = MLKEM768.keypair
    ct, ss = MLKEM768.encapsulate(pk)
    assert_equal [1184, 2400, 1088, 32], [pk, sk, ct, ss].map(&:bytesize)
    assert(([pk, sk, ct, ss].all? { |s| s.encoding == Encoding::BINARY }))
  end

  def test_round_trip
    key = MLKEM768::KeyPair.generate
    ciphertext, secret = MLKEM768.encapsulate(key.public_key)
    assert_equal secret, key.decapsulate(ciphertext)
    assert_equal secret, MLKEM768.decapsulate(ciphertext, key.secret_key)
  end

  def test_keypairs_are_random
    refute_equal MLKEM768.keypair, MLKEM768.keypair
  end

  def test_tampered_ciphertext_gives_a_different_secret
    key = MLKEM768::KeyPair.generate
    ciphertext, secret = MLKEM768.encapsulate(key.public_key)
    ciphertext.setbyte(0, ciphertext.getbyte(0) ^ 1)
    refute_equal secret, key.decapsulate(ciphertext)
  end

  def test_rejects_wrong_lengths
    pk, sk = MLKEM768.keypair
    ct, = MLKEM768.encapsulate(pk)
    assert_raises(ArgumentError) { MLKEM768.encapsulate(pk[0..-2]) }
    assert_raises(ArgumentError) { MLKEM768.decapsulate(ct + 'x', sk) }
    assert_raises(ArgumentError) { MLKEM768.decapsulate(ct, sk[0..-2]) }
    assert_raises(ArgumentError) { MLKEM768.keypair_from_seed('short') }
    assert_raises(TypeError) { MLKEM768.encapsulate(nil) }
  end

  # Arguments are converted with to_str, and the C code must read the converted strings
  def test_accepts_objects_that_convert_to_strings
    key = MLKEM768::KeyPair.generate
    ciphertext, secret = MLKEM768.encapsulate(StringLike.new(key.public_key))
    assert_equal secret, MLKEM768.decapsulate(StringLike.new(ciphertext), StringLike.new(key.secret_key))

    seed = "\x01".b * MLKEM768::KEYPAIR_SEED_BYTES
    assert_equal MLKEM768::KeyPair.from_seed(seed).public_key, MLKEM768::KeyPair.from_seed(StringLike.new(seed)).public_key

    enc_seed = "\x02".b * MLKEM768::ENCAPSULATION_SEED_BYTES
    assert_equal MLKEM768.encapsulate_with_seed(key.public_key, enc_seed), MLKEM768.encapsulate_with_seed(key.public_key, StringLike.new(enc_seed))
  end

  def test_rejects_public_key_with_out_of_range_coefficients
    assert_raises(ArgumentError) { MLKEM768.encapsulate("\xff".b * MLKEM768::PUBLIC_KEY_BYTES) }
  end

  def test_inspect_hides_secret_key
    assert_equal '#<Net::SSH::Ext::MLKEM768::KeyPair>', MLKEM768::KeyPair.generate.inspect
  end

  def test_openssh_known_answer_vectors
    vectors = openssh_kats
    assert_equal 5, vectors.size

    vectors.each_with_index do |v, i|
      key = MLKEM768::KeyPair.from_seed(v[:seed])
      assert_equal v[:pk_hash], sha3_256(key.public_key), "pk vector #{i}"
      assert_equal v[:sk_hash], sha3_256(key.secret_key), "sk vector #{i}"

      ciphertext, secret = MLKEM768.encapsulate_with_seed(key.public_key, v[:enc_seed])
      assert_equal v[:ct_hash], sha3_256(ciphertext), "ct vector #{i}"
      assert_equal v[:shared_secret], secret, "shared secret vector #{i}"
      assert_equal secret, key.decapsulate(ciphertext), "decapsulate vector #{i}"
    end
  end

  private

  def sha3_256(data)
    OpenSSL::Digest.digest('SHA3-256', data)
  end

  # Reads the vectors from OpenSSH's own regress test so they update with the vendored sources.
  def openssh_kats
    table = File.read(OPENSSH_KAT_SOURCE)[/mlkem768_kats\[\] = \{(.*?)\n\};/m, 1] or flunk 'KAT table not found'
    table.scan(/\{(.*?)\}/m).map do |(entry)|
      fields = entry.split(',').map { |field| [field.scan(/"(\h*)"/).join].pack('H*') }
      %i[seed pk_hash sk_hash enc_seed ct_hash shared_secret].zip(fields).to_h
    end
  end
end
