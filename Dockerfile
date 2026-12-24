FROM debian:bookworm

ARG chezmoi_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG CHEZMOI_RELEASE
ARG CHEZMOI_DEPENDS

RUN mkdir -p /output/DEBIAN

# Upstream's .deb, extracted by build_debian.sh: the binary and its bash, zsh
# and fish completions, at the paths upstream (and, for bash, Debian) uses.
COPY ${CHEZMOI_RELEASE}/usr/bin/chezmoi /output/usr/bin/chezmoi
COPY ${CHEZMOI_RELEASE}/usr/share/bash-completion/completions/chezmoi /output/usr/share/bash-completion/completions/chezmoi
COPY ${CHEZMOI_RELEASE}/usr/share/zsh/vendor-completions/_chezmoi /output/usr/share/zsh/vendor-completions/_chezmoi
COPY ${CHEZMOI_RELEASE}/usr/share/fish/vendor_completions.d/chezmoi.fish /output/usr/share/fish/vendor_completions.d/chezmoi.fish
RUN mkdir -p /output/usr/share/doc/chezmoi

COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/chezmoi/
COPY output/changelog.Debian /output/usr/share/doc/chezmoi/
COPY output/README.md /output/usr/share/doc/chezmoi/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/chezmoi/changelog.Debian
RUN sed -i "s/chezmoi_VERSION/$chezmoi_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control
RUN sed -i "s/CHEZMOI_DEPENDS/$CHEZMOI_DEPENDS/" /output/DEBIAN/control
# Static builds (every arch but amd64) have no dependencies: never ship an
# empty Depends field (it breaks apt-xapian-index).
RUN sed -i '/^Depends:[[:space:]]*$/d' /output/DEBIAN/control

# Normalise modes: COPY keeps the build host's (a 002 umask makes files group-writable)
RUN chmod -R u=rwX,go=rX /output && chmod 755 /output/usr/bin/chezmoi /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /chezmoi_${FULL_VERSION}.deb
