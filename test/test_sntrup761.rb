require 'test_helper'

class TestSNTRUP761 < Minitest::Test
  SNTRUP761 = Net::SSH::Ext::SNTRUP761
  StringLike = Struct.new(:to_str)

  def test_sizes
    assert_equal [1158, 1763, 1039, 32],
                 [SNTRUP761::PUBLIC_KEY_BYTES, SNTRUP761::SECRET_KEY_BYTES, SNTRUP761::CIPHERTEXT_BYTES, SNTRUP761::SHARED_SECRET_BYTES]

    pk, sk = SNTRUP761.keypair
    ct, ss = SNTRUP761.encapsulate(pk)
    assert_equal [1158, 1763, 1039, 32], [pk, sk, ct, ss].map(&:bytesize)
    assert(([pk, sk, ct, ss].all? { |s| s.encoding == Encoding::BINARY }))
  end

  def test_round_trip
    key = SNTRUP761::KeyPair.generate
    ciphertext, secret = SNTRUP761.encapsulate(key.public_key)
    assert_equal secret, key.decapsulate(ciphertext)
    assert_equal secret, SNTRUP761.decapsulate(ciphertext, key.secret_key)
  end

  def test_keypairs_and_encapsulations_are_random
    refute_equal SNTRUP761.keypair, SNTRUP761.keypair

    key = SNTRUP761::KeyPair.generate
    refute_equal SNTRUP761.encapsulate(key.public_key), SNTRUP761.encapsulate(key.public_key)
  end

  def test_tampered_ciphertext_gives_a_different_secret
    key = SNTRUP761::KeyPair.generate
    ciphertext, secret = SNTRUP761.encapsulate(key.public_key)
    ciphertext.setbyte(0, ciphertext.getbyte(0) ^ 1)
    refute_equal secret, key.decapsulate(ciphertext)
  end

  # Arguments are converted with to_str, and the C code must read the converted strings
  def test_accepts_objects_that_convert_to_strings
    key = SNTRUP761::KeyPair.generate
    ciphertext, secret = SNTRUP761.encapsulate(StringLike.new(key.public_key))
    assert_equal secret, SNTRUP761.decapsulate(StringLike.new(ciphertext), StringLike.new(key.secret_key))
  end

  def test_rejects_wrong_lengths
    pk, sk = SNTRUP761.keypair
    ct, = SNTRUP761.encapsulate(pk)
    assert_raises(ArgumentError) { SNTRUP761.encapsulate(pk[0..-2]) }
    assert_raises(ArgumentError) { SNTRUP761.decapsulate(ct + 'x', sk) }
    assert_raises(ArgumentError) { SNTRUP761.decapsulate(ct, sk[0..-2]) }
    assert_raises(TypeError) { SNTRUP761.encapsulate(nil) }
  end

  def test_inspect_hides_secret_key
    assert_equal '#<Net::SSH::Ext::SNTRUP761::KeyPair>', SNTRUP761::KeyPair.generate.inspect
  end
end
