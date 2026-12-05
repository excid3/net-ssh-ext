require 'mkmf'

$INCFLAGS << " -I$(srcdir)/compat"
$defs << '-DMISSING_BUILTIN_POPCOUNT=1' unless try_link('int main(void) { return __builtin_popcount(3u) - 2; }')

create_header
create_makefile('net/ssh/ext/net_ssh_ext')
