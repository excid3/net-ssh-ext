/*
 * Stands in for OpenSSH's includes.h so the vendored OpenSSH sources build
 * unmodified. Must stay free of OpenSSL and of Ruby headers.
 */
#ifndef NET_SSH_EXT_INCLUDES_H
#define NET_SSH_EXT_INCLUDES_H

#include "extconf.h"

#include <sys/types.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#if defined(__APPLE__)
#include <libkern/OSByteOrder.h>
#define htobe32(x) OSSwapHostToBigInt32(x)
#elif defined(_WIN32)
#define htobe32(x) __builtin_bswap32(x)
#elif defined(__linux__) || defined(__CYGWIN__)
#include <endian.h>
#else
#include <sys/endian.h>
#endif

#define USE_MLKEM768X25519 1
#define USE_SNTRUP761X25519 1

/* For openbsd-compat/sha2.c, which marks its functions for OpenBSD's libc */
#define DEF_WEAK(x) void __ssh_compat_weak_##x(void)
#if !defined(__OpenBSD__)
#define __bounded__(x, y, z)
#endif
/* mingw has neither OpenBSD's u_int*_t types nor BYTE_ORDER; Windows is little-endian */
#if defined(_WIN32)
typedef uint8_t u_int8_t;
typedef uint32_t u_int32_t;
typedef uint64_t u_int64_t;
#define LITTLE_ENDIAN 1234
#define BIG_ENDIAN 4321
#define BYTE_ORDER LITTLE_ENDIAN
#endif

#if !defined(__APPLE__) && !defined(__FreeBSD__) && !defined(__OpenBSD__) && \
    !defined(__NetBSD__) && !defined(__DragonFly__)
void net_ssh_ext_random_buf(void *buf, size_t len);
#define arc4random_buf net_ssh_ext_random_buf
#endif

void net_ssh_ext_explicit_bzero(void *buf, size_t len);
#define explicit_bzero net_ssh_ext_explicit_bzero

#endif
