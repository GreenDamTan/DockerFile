FROM debian:trixie-20261123-slim

ENV container=docker LANG=C.UTF-8
LABEL maintainer="github.com/GreenDamTan"

COPY pxvirt9/configure-debian.sh /tmp/configure-debian.sh
RUN /bin/sh /tmp/configure-debian.sh && rm /tmp/configure-debian.sh
