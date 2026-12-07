#define __STDC_WANT_LIB_EXT1__ 1
#include "includes.h"
#include "log.h"

#include <limits.h>
#include <stdio.h>

#if defined(_WIN32)
#include <windows.h>
#include <bcrypt.h>

void
net_ssh_ext_random_buf(void *buf, size_t len)
{
	if (len > ULONG_MAX || !BCRYPT_SUCCESS(BCryptGenRandom(NULL, buf,
	    (ULONG)len, BCRYPT_USE_SYSTEM_PREFERRED_RNG)))
		net_ssh_ext_fatal("BCryptGenRandom failed");
}
#elif defined(arc4random_buf)
#include <errno.h>
#include <sys/random.h>

void
net_ssh_ext_random_buf(void *buf, size_t len)
{
	uint8_t *p = buf;

	while (len > 0) {
		ssize_t r = getrandom(p, len, 0);
		if (r < 0) {
			if (errno == EINTR)
				continue;
			net_ssh_ext_fatal("getrandom failed");
		}
		p += r;
		len -= (size_t)r;
	}
}
#endif

#ifdef __APPLE__
void
net_ssh_ext_explicit_bzero(void *buf, size_t len)
{
	if (len > 0)
		memset_s(buf, len, 0, len);
}
#else
static void *(*volatile net_ssh_ext_memset)(void *, int, size_t) = memset;

void
net_ssh_ext_explicit_bzero(void *buf, size_t len)
{
	net_ssh_ext_memset(buf, 0, len);
}
#endif

void
net_ssh_ext_fatal(const char *msg)
{
	fprintf(stderr, "net-ssh-ext: fatal: %s\n", msg);
	abort();
}
