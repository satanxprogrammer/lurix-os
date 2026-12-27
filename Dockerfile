# syntax=docker/dockerfile:1
FROM --platform=linux/amd64 ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC \
    HOME=/home/lurix \
    USER=lurix \
    DISPLAY=:1 \
    SESSION=xfce \
    VNC_GEOMETRY=1440x900

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl coreutils dbus-x11 \
      xfce4 xfce4-goodies xfce4-terminal thunar \
      adwaita-icon-theme fonts-dejavu-core \
      tigervnc-standalone-server tigervnc-tools \
      novnc websockify \
      x11-xserver-utils xauth procps \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash --uid 1000 lurix \
    && install -d -o lurix -g lurix /home/lurix/.vnc \
    && install -d /usr/share/backgrounds/lurix /usr/share/doc/lurix/third-party \
    && if [ -f /usr/share/common-licenses/LGPL-2 ]; then \
         cp /usr/share/common-licenses/LGPL-2 /usr/share/doc/lurix/third-party/LGPL-2.0.txt; \
       fi

COPY wallpaper/ /tmp/lurix-wallpaper/
RUN if [ -f /tmp/lurix-wallpaper/default.png ]; then \
      install -m 0644 /tmp/lurix-wallpaper/default.png /usr/share/backgrounds/lurix/default.png; \
    fi \
    && rm -rf /tmp/lurix-wallpaper

COPY docker/entrypoint.sh /usr/local/bin/lurix-entrypoint
COPY docker/xstartup /usr/local/bin/lurix-xstartup
COPY docker/apply-theme.sh /usr/local/bin/lurix-apply-theme
COPY docker/install-hexface.sh /usr/local/sbin/lurix-install-hexface
RUN chmod 0755 /usr/local/bin/lurix-entrypoint /usr/local/bin/lurix-xstartup \
      /usr/local/bin/lurix-apply-theme /usr/local/sbin/lurix-install-hexface

ARG INSTALL_HEXFACE=0
RUN if [ "$INSTALL_HEXFACE" = "1" ]; then /usr/local/sbin/lurix-install-hexface; \
    elif [ "$INSTALL_HEXFACE" != "0" ]; then echo "INSTALL_HEXFACE must be 0 or 1" >&2; exit 2; fi

WORKDIR /home/lurix
USER lurix
EXPOSE 6080
ENTRYPOINT ["/usr/local/bin/lurix-entrypoint"]
