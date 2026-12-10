# PXVirt 9 容器

| 架构 | Debian 基础镜像标签 | PXVirt 9 标签 |
| --- | --- | --- |
| `amd64` | `debian-trixie-20261123-amd64` | `pxvirt-9.0.10-2-amd64` |
| `arm64` | `debian-trixie-20261123-arm64` | `pxvirt-9.0.10-2-arm64` |
| `loong64` | `debian-trixie-20250803-loong64` | `pxvirt-9.0.10-2-loong64` |

镜像仓库为 `makedie/proxmox_ve`。`amd64` 和 `arm64` 从官方 `debian:trixie-20261123-slim` 构建基础镜像。`loong64` 从 `loong64/ports.list` 中的 Lierfang Debian Ports 快照生成最小 rootfs。三个架构使用同一个 PXVirt Dockerfile。

## 构建

在仓库根目录用 Linux 或 WSL 执行。选择一个架构，先构建基础镜像，再构建 PXVirt 镜像。

```sh
arch=amd64 # amd64、arm64 或 loong64
bash ProxmoxVE/pxvirt9/build.sh base "$arch"
bash ProxmoxVE/pxvirt9/build.sh image "$arch"
```

脚本使用 Docker 的 `default` 构建器，并将镜像加载到本地镜像库。跨架构构建需要宿主机注册相应的 QEMU `binfmt` 处理器。例如，在 amd64 主机上构建 arm64 和 loong64 时，可执行：

```sh
docker run --privileged --rm tonistiigi/binfmt --install arm64,loong64
```

LoongArch 的 bootstrap 容器会通过 `mmdebstrap` 安装 rootfs。该容器需要 `--privileged` 来挂载 rootfs 安装期间使用的文件系统。在原生 loong64 Docker 主机上，bootstrap 工具容器通过 amd64 `binfmt` 运行。

在 WSL 上，工作区位于 D 盘时，LoongArch 的临时 rootfs tar 写入 D 盘的 `tmp/pxvirt9/`，构建结束后清理。Docker 镜像及其构建缓存由 Docker 引擎存放。磁盘空间有限时，逐个架构构建，并在各轮构建之间检查 WSL 虚拟盘所在的 Windows 卷。

## 运行

使用与宿主机匹配的镜像标签，并将 `192.168.1.10` 替换为宿主机地址。需要 KVM 时，宿主机须提供 `/dev/kvm`。

```sh
docker run -d --name pve --hostname pve --network host --privileged \
  --add-host pve:192.168.1.10 \
  -e root_password='<登录密码>' \
  makedie/proxmox_ve:pxvirt-9.0.10-2-amd64
```

Web 界面使用宿主机的 `8006` 端口。容器部署的其他约定见 [ProxmoxVE 说明](../readme.md)。

## 发布

构建脚本只加载本地镜像。发布对应架构时，先推送基础镜像，再推送 PXVirt 镜像：

```sh
docker push makedie/proxmox_ve:debian-trixie-20261123-amd64
docker push makedie/proxmox_ve:pxvirt-9.0.10-2-amd64
docker buildx imagetools inspect makedie/proxmox_ve:pxvirt-9.0.10-2-amd64
```
