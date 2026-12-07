/* Compiles the vendored OpenSSH sntrup761 source against the shims in compat/. */
#include "includes.h"
#include "crypto_api.h"

/* Its 64-bit helpers return int on purpose; OpenSSH builds it without -Wshorten-64-to-32 */
#if defined(__clang__)
#pragma clang diagnostic ignored "-Wshorten-64-to-32"
#endif

/* Upstream defines these in kexsntrup761x25519.c, which is not vendored */
volatile crypto_int16 crypto_int16_optblocker = 0;
volatile crypto_int32 crypto_int32_optblocker = 0;
volatile crypto_int64 crypto_int64_optblocker = 0;

#include "vendor/openssh/sntrup761.c"
