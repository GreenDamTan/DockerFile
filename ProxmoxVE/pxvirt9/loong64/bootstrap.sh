#!/bin/sh
set -eu
export DEBIAN_FRONTEND=noninteractive

apt-get -o APT::Update::Error-Mode=any update
apt-get install -y --no-install-recommends ca-certificates mmdebstrap

# The builder provides native execution or a binfmt handler for loong64.
mmdebstrap --mode=root --variant=minbase --architectures=loong64 \
    --include=ca-certificates --skip=check/qemu \
    sid /output/rootfs.tar "$(cat /bootstrap/ports.list)"
