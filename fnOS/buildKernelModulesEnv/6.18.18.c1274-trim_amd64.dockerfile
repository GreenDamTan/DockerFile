FROM makedie/fnos:kernHead-baseEnv-amd64

COPY script/signforfn.sh /usr/bin/signforfn.sh

ENV BaseURL="https://download.liveupdate.fnnas.com/x86/kernel"
ENV PKG="linux-headers-6.18.18.c1274-trim_6.18.18.c1274-trim-1274_amd64.deb"
ENV dlkey="NxgGGmkvKxgVPyo4N2c2bDwLFm4="

RUN signed_url="$(bash /usr/bin/signforfn.sh "$dlkey" "$BaseURL/$PKG")" && \
    wget -q -O "$PKG" "$signed_url" && \
    echo "14679686fae649f909bf05fb612ea4bd34dffc92e14d9608bc05743ba197dd33  $PKG" | sha256sum -c - && \
    dpkg -i "$PKG" && \
    test -f /lib/modules/6.18.18.c1274-trim/build/Makefile && \
    rm -f "$PKG"

ENV fake_uname_a="Linux GreenDamTan 6.18.18.c1274-trim #1274 SMP PREEMPT_DYNAMIC Fri Nov 27 10:43:21 UTC 2026 x86_64 GNU/Linux"
COPY script/uname /tmp
RUN mv -f /tmp/uname /usr/bin/uname && \
    chmod a+x /usr/bin/uname && \
    uname -r && \
    uname -v && \
    uname -a
