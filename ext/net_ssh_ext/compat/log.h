#ifndef NET_SSH_EXT_LOG_H
#define NET_SSH_EXT_LOG_H

void net_ssh_ext_fatal(const char *msg) __attribute__((noreturn));
#define fatal_f(msg) net_ssh_ext_fatal(msg)

#endif
