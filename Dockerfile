FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
RUN apt-get update && apt-get install -y --no-install-recommends gnupg rsync bsdextrautils openssl python3 xz-utils file && rm -rf /var/lib/apt/lists/*
COPY QDK/shared /usr/share/QDK
RUN mkdir -p /etc/config && sed '2cQDK_PATH_P=/usr/share' /usr/share/QDK/qdk.conf >/etc/config/qdk.conf
ENTRYPOINT ["bash","/usr/share/QDK/bin/qbuild"]
COPY QDK/src/qpkg_encrypt.c /tmp/
RUN apt-get update && apt-get install -y gcc libc6-dev && gcc /tmp/qpkg_encrypt.c -o /usr/bin/qpkg_encrypt
# Avoid counting short pipe reads as full blocks; BusyBox lacks iflag=fullblock.
RUN sed -i '993s@/bin/cat | /bin/dd bs=1024 count=.* of=@/usr/bin/head -c $data_len | /bin/dd bs=1024 of=@;1619s/bs=1024/iflag=fullblock bs=1024/' /usr/share/QDK/bin/qbuild
