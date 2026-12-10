#!/usr/bin/env bash
# One-time Codespace setup: Niobium client build + fog CLI + Claude Code + OpenSSL 3.5 (for ML-KEM / ML-DSA)
set -euo pipefail
sudo apt-get update
sudo apt-get install -y build-essential cmake libssl-dev libyaml-cpp-dev python3 git curl

# 1. niobium-client beside this repo (CLAUDE.md expects ../niobium-client)
cd /workspaces
[ -d niobium-client ] || git clone https://github.com/NiobiumInc/niobium-client.git
cd niobium-client
make sync
make release -j"$(nproc)"
make install-release
make install-cli            # fog + nbcc_fhetch_replay -> ~/.local/bin

# 2. Claude Code (sign in on first run with `claude`)
npm install -g @anthropic-ai/claude-code

# 3. OpenSSL 3.5 CLI in /opt/openssl35 for the post-quantum pieces (system OpenSSL stays for the build)
cd /tmp
curl -sSL -o openssl.tgz https://github.com/openssl/openssl/releases/download/openssl-3.5.4/openssl-3.5.4.tar.gz
tar xzf openssl.tgz && cd openssl-3.5.4
./Configure --prefix=/opt/openssl35 --libdir=lib no-tests "-Wl,-rpath,/opt/openssl35/lib" >/dev/null
make -j"$(nproc)" >/dev/null && sudo make install_sw >/dev/null

echo "Setup done. Next: fog login -u <your Fog email>"
