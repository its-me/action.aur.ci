FROM ghcr.io/its-me/archlinux:builder

# makepkg refuses to run as root; paru -B needs sudo to install build dependencies
RUN useradd -m builder && \
    echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
