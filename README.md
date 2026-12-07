# net-ssh-ext

Optional native extension for [net-ssh](https://github.com/net-ssh/net-ssh): code net-ssh runs
natively when this gem is installed, for algorithms Ruby's `openssl` gem does not offer yet or for
speed. Crypto primitives taken unmodified from OpenSSH come first; they do not need OpenSSL.

## How net-ssh uses it

Add `net-ssh-ext` to your Gemfile next to `net-ssh`. net-ssh tries `require 'net/ssh/ext'` and, if
that works, enables what depends on it, the same way it handles `ed25519` and `bcrypt_pbkdf`.
Without the gem nothing changes; for ML-KEM-768 net-ssh falls back to an `openssl` gem with KEM
support when there is one. OpenSSL has no sntrup761, so `sntrup761x25519-sha512` (and its older name
`sntrup761x25519-sha512@openssh.com`) needs this gem.

## Primitives

| Module                     | Algorithm                        | Used by net-ssh for          |
| -------------------------- | -------------------------------- | ---------------------------- |
| `Net::SSH::Ext::MLKEM768`  | ML-KEM-768 (FIPS 203)            | `mlkem768x25519-sha256` kex  |
| `Net::SSH::Ext::SNTRUP761` | Streamlined NTRU Prime sntrup761 | `sntrup761x25519-sha512` kex |

```ruby
require 'net/ssh/ext'

key = Net::SSH::Ext::MLKEM768::KeyPair.generate                    # public key 1184, secret key 2400 bytes
ciphertext, secret = Net::SSH::Ext::MLKEM768.encapsulate(key.public_key)  # 1088, 32 bytes
key.decapsulate(ciphertext) == secret                               # => true

key = Net::SSH::Ext::SNTRUP761::KeyPair.generate                   # public key 1158, secret key 1763 bytes
ciphertext, secret = Net::SSH::Ext::SNTRUP761.encapsulate(key.public_key) # 1039, 32 bytes
key.decapsulate(ciphertext) == secret                               # => true
```

Each native piece is one C file plus one Ruby file (`ext/net_ssh_ext/mlkem768.c`,
`lib/net/ssh/ext/mlkem768.rb`), all built into one extension, `net/ssh/ext/net_ssh_ext`.

## Precompiled gems

Releases include precompiled gems for Ruby 3.3, 3.4 and 4.0 on Linux (glibc and musl; x86_64 and aarch64), macOS
(x86_64 and arm64) and Windows (x64-mingw-ucrt). The Linux ones need RubyGems 3.3.22 or newer. Anywhere else, or with
`gem install net-ssh-ext --platform ruby`, the source gem is compiled, which needs a C compiler.

RubyGems before 3.2 and Bundler before 2.2 (the ones in Ruby 2.6 and 2.7) pick a precompiled gem without checking its
Ruby version and then refuse to install it. Update them (`gem update --system 3.3.27`), or ask for the source gem with
`--platform ruby` or `bundle config set force_ruby_platform true`.

`bundle exec rake native:dock:x86_64-linux-musl` builds one into `pkg/`; it needs Docker.

## Vendored OpenSSH sources

`ext/net_ssh_ext/vendor/openssh/` holds files copied byte-for-byte from
[openssh-portable](https://github.com/openssh/openssh-portable): `libcrux-mlkem-mldsa.c` and
`libcrux_internal.h` (libcrux's formally verified ML-KEM/ML-DSA, as extracted by OpenSSH),
`sntrup761.c` (public domain), `openbsd-compat/sha2.c` and `openbsd-compat/bsd-sha2.h` (SHA-512 for
sntrup761), OpenSSH's `LICENCE`, and `regress/unittests/crypto/test_mlkem.c`, whose known-answer
vectors the tests read. OpenSSH ships no sntrup761 vectors; its tests are round trips here and
interoperability with OpenSSH's sshd in net-ssh.
`UPSTREAM.yml` records each file's upstream path, tag, commit and SHA-256. Currently `V_10_6_P2`.

Never edit those files. The OpenSSH headers they include (`includes.h`, `log.h`, `crypto_api.h`) are
replaced by small shims in `ext/net_ssh_ext/compat/`.

## Updating OpenSSH

```sh
script/update-openssh V_10_7_P1   # fetch the listed files at that tag, rewrite UPSTREAM.yml, show the diff
bundle exec rake                  # verify checksums, rebuild, run the tests (including the KATs)
```

`script/update-openssh --check` compares the vendored files with the latest OpenSSH release and exits
1 if any changed or disappeared upstream; a weekly workflow runs it. `rake vendor:verify` checks the
local copies against `UPSTREAM.yml` offline. To vendor another file, add its `path` and
`upstream_path` to `UPSTREAM.yml` and run an update.

## Development

```sh
bundle install
bundle exec rake compile test
```

## License

MIT (see `LICENSE`), except the vendored OpenSSH files, which keep their own licences: ISC-style for
OpenSSH's code, MIT for libcrux, 3-clause BSD for `openbsd-compat/`, public domain for
`sntrup761.c` and the regress test.
