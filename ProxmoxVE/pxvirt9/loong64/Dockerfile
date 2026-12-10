FROM scratch

ADD rootfs.tar /
ENV container=docker LANG=C.UTF-8
LABEL maintainer="github.com/GreenDamTan"

COPY configure-debian.sh /tmp/configure-debian.sh
RUN /bin/sh /tmp/configure-debian.sh && rm /tmp/configure-debian.sh
