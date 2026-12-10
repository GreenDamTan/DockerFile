ARG BASE_IMAGE=makedie/proxmox_ve:debian-trixie-20261123-amd64
FROM ${BASE_IMAGE}

ARG TARGETARCH
ARG PXVIRT_VERSION
ARG PROXMOX_VE_VERSION
ARG PVE_MANAGER_VERSION
ARG QEMU_SERVER_VERSION
ARG PVE_QEMU_KVM_VERSION
ARG DEBIAN_FRONTEND=noninteractive

EXPOSE 8006

COPY tools/fakeDeb/ /tmp/mock/
RUN set -eu; \
    find /tmp/mock -type d -exec chmod 0755 {} +; \
    find /tmp/mock -type f -exec chmod 0644 {} +; \
    chmod 0755 /tmp/mock/ifupdown2_mock/usr/sbin/ifreload; \
    for package in /tmp/mock/*_mock; do dpkg-deb --build "$package"; done; \
    dpkg -i /tmp/mock/*.deb; \
    rm -rf /tmp/mock

# pve-manager's postinst reads aplinfo.dat even on Debian slim.
RUN set -eu; \
    printf '%s\n' 'path-include=/usr/share/doc/pve-manager/aplinfo.dat' \
        >/etc/dpkg/dpkg.cfg.d/zz-pxvirt; \
    install -d -m 0755 /etc/apt/keyrings; \
    curl -fsSL --retry 3 https://cn.mirrors.lierfang.com/pxcloud/lierfang.gpg \
        -o /etc/apt/keyrings/lierfang.gpg; \
    chmod 0644 /etc/apt/keyrings/lierfang.gpg; \
    printf 'Types: deb\nURIs: https://cn.mirrors.lierfang.com/pxcloud/pxvirt/\nSuites: trixie\nComponents: main ceph-squid\nArchitectures: %s\nSigned-By: /etc/apt/keyrings/lierfang.gpg\n' \
        "$TARGETARCH" >/etc/apt/sources.list.d/pxvirt.sources; \
    printf '#!/bin/sh\nexit 101\n' >/usr/sbin/policy-rc.d; \
    chmod 0755 /usr/sbin/policy-rc.d; \
    apt-get -o APT::Key::GPGVCommand=/usr/bin/gpgv -o APT::Update::Error-Mode=any update; \
    apt-get install -y --no-install-recommends \
        "pxvirt=${PXVIRT_VERSION}" "proxmox-ve=${PROXMOX_VE_VERSION}" \
        "pve-manager=${PVE_MANAGER_VERSION}" "qemu-server=${QEMU_SERVER_VERSION}" \
        "pve-qemu-kvm=${PVE_QEMU_KVM_VERSION}"; \
    for source in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do \
        if [ -f "$source" ] && grep -q 'enterprise\.proxmox\.com' "$source"; then \
            mv "$source" "${source}.disabled"; \
        fi; \
    done; \
    rm /usr/sbin/policy-rc.d; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*

RUN sed -i 's/max_workers => 3/max_workers => 1/g' \
        /usr/share/perl5/PVE/Service/pveproxy.pm \
        /usr/share/perl5/PVE/Service/pvedaemon.pm

COPY tools/pve-fake-subscription_0.0.9.deb /tmp/
RUN set -eu; \
    dpkg -i /tmp/pve-fake-subscription_0.0.9.deb; \
    rm /tmp/pve-fake-subscription_0.0.9.deb; \
    sed -i 's|YajuuSenpai|github.com/greendamtan/|g' /usr/bin/pve-fake-subscription; \
    /usr/bin/pve-fake-subscription || :

RUN --mount=type=bind,source=tools/romfile,target=/tmp/romfile \
    if [ "$TARGETARCH" = amd64 ]; then install -D -m 0644 /tmp/romfile/CWWK.bin /usr/share/kvm/CWWK.bin; fi

RUN systemctl disable openvswitch-switch.service && \
    systemctl mask apparmor.service postfix.service spiceproxy.service \
        pve-daily-update.timer apt-daily-upgrade.timer apt-daily.timer \
        pve-firewall.service pvefw-logger.service \
        pve-ha-lrm.service pve-ha-crm.service corosync.service pvescheduler.service && \
    systemctl enable pvestatd.service pveproxy.service pvebanner.service

VOLUME ["/var/lib/pve-cluster", "/var/lib/vz", "/var/log"]

COPY --chmod=0755 tools/entrypoint.sh /entrypoint.sh
# Shared scripts can be checked out with CRLF on Windows.
RUN sed -i 's/\r$//' /entrypoint.sh /usr/sbin/ifreload /etc/network/interfaces
ENTRYPOINT ["/entrypoint.sh"]
STOPSIGNAL SIGINT
CMD ["/lib/systemd/systemd", "log-level=info", "unit=sysinit.target"]
