#ifndef NET_SSH_EXT_H
#define NET_SSH_EXT_H

#include <ruby.h>

extern VALUE mNetSSHExt;

void net_ssh_ext_check_length(VALUE *str, long expected, const char *what);

void Init_net_ssh_ext_mlkem768(void);
void Init_net_ssh_ext_sntrup761(void);

#endif
