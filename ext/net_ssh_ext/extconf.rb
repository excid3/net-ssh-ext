require 'mkmf'

$INCFLAGS << " -I$(srcdir)/compat -I$(srcdir)/vendor/openssh"
$defs << '-DMISSING_BUILTIN_POPCOUNT=1' unless try_link('int main(void) { return __builtin_popcount(3u) - 2; }')

# GCC 10 hits an internal compiler error vectorizing the vendored code at -O3.
$CFLAGS << ' -fno-tree-loop-vectorize' if try_compile(<<~SRC)
  #if !defined(__GNUC__) || defined(__clang__) || __GNUC__ >= 11
  #error unaffected
  #endif
SRC

if $mingw && !have_library('bcrypt', 'BCryptGenRandom', %w[windows.h bcrypt.h])
  abort 'BCryptGenRandom is required'
end

create_header
create_makefile('net/ssh/ext/net_ssh_ext')
