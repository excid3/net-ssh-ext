#include "net_ssh_ext.h"
#include "crypto_api.h"

#define PK_BYTES crypto_kem_mlkem768_PUBLICKEYBYTES
#define SK_BYTES crypto_kem_mlkem768_SECRETKEYBYTES
#define CT_BYTES crypto_kem_mlkem768_CIPHERTEXTBYTES
#define SS_BYTES crypto_kem_mlkem768_BYTES
#define KEYPAIR_SEED_BYTES crypto_kem_mlkem768_KEYPAIRSEEDBYTES
#define ENC_SEED_BYTES crypto_kem_mlkem768_ENCSEEDBYTES

static VALUE
keypair_from(int seeded, VALUE seed)
{
	VALUE pk = rb_str_new(NULL, PK_BYTES);
	VALUE sk = rb_str_new(NULL, SK_BYTES);

	if (seeded) {
		net_ssh_ext_check_length(&seed, KEYPAIR_SEED_BYTES, "seed");
		crypto_kem_mlkem768_keypair_seeded((uint8_t *)RSTRING_PTR(pk),
		    (uint8_t *)RSTRING_PTR(sk), (const uint8_t *)RSTRING_PTR(seed));
	} else {
		crypto_kem_mlkem768_keypair((uint8_t *)RSTRING_PTR(pk),
		    (uint8_t *)RSTRING_PTR(sk));
	}
	return rb_assoc_new(pk, sk);
}

/* MLKEM768.keypair -> [public_key, secret_key] */
static VALUE
mlkem768_keypair(VALUE self)
{
	return keypair_from(0, Qnil);
}

/* Deterministic key generation from a 64 byte seed (d || z), for known-answer tests. */
static VALUE
mlkem768_keypair_from_seed(VALUE self, VALUE seed)
{
	return keypair_from(1, seed);
}

static VALUE
encapsulate_with(VALUE pk, int seeded, VALUE seed)
{
	VALUE ct = rb_str_new(NULL, CT_BYTES);
	VALUE ss = rb_str_new(NULL, SS_BYTES);
	int r;

	net_ssh_ext_check_length(&pk, PK_BYTES, "public key");
	if (seeded) {
		net_ssh_ext_check_length(&seed, ENC_SEED_BYTES, "seed");
		r = crypto_kem_mlkem768_enc_seeded((uint8_t *)RSTRING_PTR(ct),
		    (uint8_t *)RSTRING_PTR(ss), (const uint8_t *)RSTRING_PTR(pk),
		    (const uint8_t *)RSTRING_PTR(seed));
	} else {
		r = crypto_kem_mlkem768_enc((uint8_t *)RSTRING_PTR(ct),
		    (uint8_t *)RSTRING_PTR(ss), (const uint8_t *)RSTRING_PTR(pk));
	}
	if (r != 0)
		rb_raise(rb_eArgError, "invalid ML-KEM-768 public key");
	return rb_assoc_new(ct, ss);
}

/* MLKEM768.encapsulate(public_key) -> [ciphertext, shared_secret] */
static VALUE
mlkem768_encapsulate(VALUE self, VALUE pk)
{
	return encapsulate_with(pk, 0, Qnil);
}

/* Deterministic encapsulation from a 32 byte seed, for known-answer tests. */
static VALUE
mlkem768_encapsulate_with_seed(VALUE self, VALUE pk, VALUE seed)
{
	return encapsulate_with(pk, 1, seed);
}

/* MLKEM768.decapsulate(ciphertext, secret_key) -> shared_secret */
static VALUE
mlkem768_decapsulate(VALUE self, VALUE ct, VALUE sk)
{
	VALUE ss = rb_str_new(NULL, SS_BYTES);

	net_ssh_ext_check_length(&ct, CT_BYTES, "ciphertext");
	net_ssh_ext_check_length(&sk, SK_BYTES, "secret key");
	crypto_kem_mlkem768_dec((uint8_t *)RSTRING_PTR(ss),
	    (const uint8_t *)RSTRING_PTR(ct), (const uint8_t *)RSTRING_PTR(sk));
	return ss;
}

void
Init_net_ssh_ext_mlkem768(void)
{
	VALUE m = rb_define_module_under(mNetSSHExt, "MLKEM768");

	rb_define_const(m, "PUBLIC_KEY_BYTES", INT2NUM(PK_BYTES));
	rb_define_const(m, "SECRET_KEY_BYTES", INT2NUM(SK_BYTES));
	rb_define_const(m, "CIPHERTEXT_BYTES", INT2NUM(CT_BYTES));
	rb_define_const(m, "SHARED_SECRET_BYTES", INT2NUM(SS_BYTES));
	rb_define_const(m, "KEYPAIR_SEED_BYTES", INT2NUM(KEYPAIR_SEED_BYTES));
	rb_define_const(m, "ENCAPSULATION_SEED_BYTES", INT2NUM(ENC_SEED_BYTES));

	rb_define_module_function(m, "keypair", mlkem768_keypair, 0);
	rb_define_module_function(m, "keypair_from_seed", mlkem768_keypair_from_seed, 1);
	rb_define_module_function(m, "encapsulate", mlkem768_encapsulate, 1);
	rb_define_module_function(m, "encapsulate_with_seed", mlkem768_encapsulate_with_seed, 2);
	rb_define_module_function(m, "decapsulate", mlkem768_decapsulate, 2);
}
