FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e AS stage
RUN set -eux; mkdir -p /rootfs/bin /rootfs/lib /rootfs/etc /rootfs/tmp /rootfs/work; \
    cp -p /bin/busybox /rootfs/bin/busybox; cp -L /lib/ld-musl-*.so.1 /rootfs/lib/; \
    for applet in chown; do ln -s busybox "/rootfs/bin/$applet"; done; \
    printf '%s\n' 'root:x:0:0:root:/root:/sbin/nologin' 'hhf:x:1000:1000:hhf:/work:/sbin/nologin' >/rootfs/etc/passwd; \
    printf '%s\n' 'root:x:0:root' 'hhf:x:1000:hhf' >/rootfs/etc/group; chmod 1777 /rootfs/tmp; chown 1000:1000 /rootfs/work
FROM scratch
COPY --from=stage /rootfs/ /
ENV HOME=/work
WORKDIR /work
USER 1000:1000
ENTRYPOINT ["/bin/chown"]
CMD ["--help"]
LABEL org.opencontainers.image.vendor="HHF Technology" org.opencontainers.image.title="HHF independent chown utility"
