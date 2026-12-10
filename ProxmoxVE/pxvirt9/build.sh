#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: bash %s {base|image} {amd64|arm64|loong64}\n' "$0" >&2
    exit 2
}

[[ $# == 2 ]] || usage
action=$1
arch=$2
[[ $action == base || $action == image ]] || usage

pxvirt_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
proxmox_dir=$(dirname -- "$pxvirt_dir")
repo_dir=$(dirname -- "$proxmox_dir")
image_repo=makedie/proxmox_ve
bootstrap_image=debian:trixie-20261123-slim
pxvirt_version=9.0.0
proxmox_ve_version=9.0.0
pve_manager_version=9.0.10-2
qemu_server_version=9.0.22
pve_qemu_kvm_version=10.0.2-4+port1

case "$arch" in
    amd64|arm64) base_date=20261123 ;;
    loong64) base_date=20250803 ;;
    *) usage ;;
esac

base_image=$image_repo:debian-trixie-$base_date-$arch
pxvirt_image=$image_repo:pxvirt-$pve_manager_version-$arch
build=(docker buildx build --builder default --load --platform "linux/$arch")

if [[ $action == image ]]; then
    if [[ $(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$base_image") != "linux/$arch" ]]; then
        printf 'Build %s first with: bash %s base %s\n' "$base_image" "$0" "$arch" >&2
        exit 1
    fi
    "${build[@]}" -t "$pxvirt_image" -f "$pxvirt_dir/Dockerfile" \
        --build-arg "BASE_IMAGE=$base_image" \
        --build-arg "PXVIRT_VERSION=$pxvirt_version" \
        --build-arg "PROXMOX_VE_VERSION=$proxmox_ve_version" \
        --build-arg "PVE_MANAGER_VERSION=$pve_manager_version" \
        --build-arg "QEMU_SERVER_VERSION=$qemu_server_version" \
        --build-arg "PVE_QEMU_KVM_VERSION=$pve_qemu_kvm_version" \
        "$proxmox_dir"
elif [[ $arch == loong64 ]]; then
    output_dir=$repo_dir/tmp/pxvirt9
    mkdir -p -- "$output_dir"
    context=$(mktemp -d "$output_dir/loong64.XXXXXXXX")
    trap 'rm -rf -- "$context"' EXIT
    # Use a native Debian builder on amd64/arm64, with loong64 binfmt enabled.
    # On a loong64 Docker host, run the bootstrap tooling via amd64 binfmt.
    host_arch=$(docker version --format '{{.Server.Arch}}')
    bootstrap_arch=$host_arch
    if [[ $host_arch == loong64 ]]; then bootstrap_arch=amd64; fi
    docker run --rm --privileged --platform "linux/$bootstrap_arch" \
        --mount "type=bind,src=$pxvirt_dir/loong64,dst=/bootstrap,readonly" \
        --mount "type=bind,src=$context,dst=/output" \
        "$bootstrap_image" /bin/sh /bootstrap/bootstrap.sh
    cp -- "$pxvirt_dir/configure-debian.sh" "$context/"
    "${build[@]}" -t "$base_image" -f "$pxvirt_dir/loong64/Dockerfile" "$context"
else
    "${build[@]}" -t "$base_image" -f "$pxvirt_dir/debian.dockerfile" "$proxmox_dir"
fi
