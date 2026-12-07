#include "net_ssh_ext.h"
#include "crypto_api.h"

#define PK_BYTES crypto_kem_sntrup761_PUBLICKEYBYTES
#define SK_BYTES crypto_kem_sntrup761_SECRETKEYBYTES
#define CT_BYTES crypto_kem_sntrup761_CIPHERTEXTBYTES
#define SS_BYTES crypto_kem_sntrup761_BYTES

/* SNTRUP761.keypair -> [public_key, secret_key] */
static VALUE
sntrup761_keypair(VALUE self)
{
	VALUE pk = rb_str_new(NULL, PK_BYTES);
	VALUE sk = rb_str_new(NULL, SK_BYTES);

	crypto_kem_sntrup761_keypair((unsigned char *)RSTRING_PTR(pk),
	    (unsigned char *)RSTRING_PTR(sk));
	return rb_assoc_new(pk, sk);
}

/* SNTRUP761.encapsulate(public_key) -> [ciphertext, shared_secret] */
static VALUE
sntrup761_encapsulate(VALUE self, VALUE pk)
{
	VALUE ct = rb_str_new(NULL, CT_BYTES);
	VALUE ss = rb_str_new(NULL, SS_BYTES);

	net_ssh_ext_check_length(&pk, PK_BYTES, "public key");
	crypto_kem_sntrup761_enc((unsigned char *)RSTRING_PTR(ct),
	    (unsigned char *)RSTRING_PTR(ss), (const unsigned char *)RSTRING_PTR(pk));
	return rb_assoc_new(ct, ss);
}

/* SNTRUP761.decapsulate(ciphertext, secret_key) -> shared_secret */
static VALUE
sntrup761_decapsulate(VALUE self, VALUE ct, VALUE sk)
{
	VALUE ss = rb_str_new(NULL, SS_BYTES);

	net_ssh_ext_check_length(&ct, CT_BYTES, "ciphertext");
	net_ssh_ext_check_length(&sk, SK_BYTES, "secret key");
	crypto_kem_sntrup761_dec((unsigned char *)RSTRING_PTR(ss),
	    (const unsigned char *)RSTRING_PTR(ct), (const unsigned char *)RSTRING_PTR(sk));
	return ss;
}

void
Init_net_ssh_ext_sntrup761(void)
{
	VALUE m = rb_define_module_under(mNetSSHExt, "SNTRUP761");

	rb_define_const(m, "PUBLIC_KEY_BYTES", INT2NUM(PK_BYTES));
	rb_define_const(m, "SECRET_KEY_BYTES", INT2NUM(SK_BYTES));
	rb_define_const(m, "CIPHERTEXT_BYTES", INT2NUM(CT_BYTES));
	rb_define_const(m, "SHARED_SECRET_BYTES", INT2NUM(SS_BYTES));

	rb_define_module_function(m, "keypair", sntrup761_keypair, 0);
	rb_define_module_function(m, "encapsulate", sntrup761_encapsulate, 1);
	rb_define_module_function(m, "decapsulate", sntrup761_decapsulate, 2);
}
