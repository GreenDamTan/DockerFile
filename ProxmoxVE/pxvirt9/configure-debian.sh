#!/bin/sh
set -eu
export DEBIAN_FRONTEND=noninteractive

printf '%s\n' \
    'APT::Install-Recommends "0";' \
    'APT::Install-Suggests "0";' >/etc/apt/apt.conf.d/00-custom

# Package installation must not start daemons inside the build container.
printf '#!/bin/sh\nexit 101\n' >/usr/sbin/policy-rc.d
chmod 0755 /usr/sbin/policy-rc.d
apt-get -o APT::Update::Error-Mode=any update
apt-get install -y --no-install-recommends \
    apt-utils busybox ca-certificates curl gpgv locales mdevctl \
    openvswitch-switch pciutils screen systemd-sysv vim wget

busybox --install
sed -i 's/^# *en_US.UTF-8 UTF-8$/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
printf '%s\n' 'Asia/Shanghai' >/etc/timezone
printf '%s\n' 'LANG=en_US.UTF-8' >/etc/default/locale
printf '%s\n' 'root:root' | chpasswd
systemctl set-default multi-user.target
systemctl mask systemd-logind.service getty@tty1.service \
    sleep.target suspend.target hibernate.target hybrid-sleep.target

rm -f /usr/sbin/policy-rc.d
apt-get clean
rm -rf /var/lib/apt/lists/*
