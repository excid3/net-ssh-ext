#include "net_ssh_ext.h"

VALUE mNetSSHExt;

/*
 * Converts *str with to_str in place, so the caller reads the converted
 * string's bytes, and checks its length.
 */
void
net_ssh_ext_check_length(VALUE *str, long expected, const char *what)
{
	StringValue(*str);
	if (RSTRING_LEN(*str) != expected)
		rb_raise(rb_eArgError, "%s must be %ld bytes, got %ld", what,
		    expected, RSTRING_LEN(*str));
}

void
Init_net_ssh_ext(void)
{
	VALUE mNet = rb_define_module("Net");
	VALUE mSSH = rb_define_module_under(mNet, "SSH");

	mNetSSHExt = rb_define_module_under(mSSH, "Ext");

	Init_net_ssh_ext_mlkem768();
}
