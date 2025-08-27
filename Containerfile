FROM ubuntu:24.04

# Install podman
RUN apt-get update && apt-get install -y podman libcap2-bin && rm -rf /var/lib/apt/lists/*
# Properly set caps
RUN chmod u-s /usr/bin/new*idmap && setcap cap_setuid+ep /usr/bin/newuidmap && setcap cap_setgid+ep /usr/bin/newgidmap

# Setup podman user (See https://github.com/containers/image_build/blob/056267b46a4b3dc6a2cd2a99885a592844956e15/podman/Containerfile#L73)
# It's assumed `podman` will end up with UID/GID 1000
RUN userdel ubuntu -r && useradd podman -m && \
    echo -e "root:1:65535\npodman:1:999\npodman:1001:64535" > /etc/subuid && \
    echo -e "root:1:65535\npodman:1:999\npodman:1001:64535" > /etc/subgid

COPY /containers.conf /etc/containers/containers.conf
COPY /podman-containers.conf /home/podman/.config/containers/containers.conf

# Set volume so the folder isn't on overlayfs, and thus can be used for overlayfs
VOLUME /home/podman/.local/share/containers

USER podman
