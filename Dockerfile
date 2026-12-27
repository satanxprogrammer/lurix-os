# syntax=docker/dockerfile:1
FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Etc/UTC \
    HOME=/home/lurix \
    USER=lurix \
    DISPLAY=:1 \
    SESSION=xfce \
    VNC_GEOMETRY=1440x900 \
    LIBGL_ALWAYS_SOFTWARE=true \
    GALLIUM_DRIVER=llvmpipe \
    VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.x86_64.json

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl coreutils dbus-x11 util-linux \
      xfce4 xfce4-goodies xfce4-terminal thunar \
      adwaita-icon-theme gnome-themes-extra fonts-dejavu-core \
      tigervnc-standalone-server tigervnc-tools \
      novnc websockify scrot python3 \
      libgl1-mesa-dri mesa-utils mesa-vulkan-drivers vulkan-tools \
      x11-xserver-utils xauth procps \
    && rm -rf /var/lib/apt/lists/*

# Do not assume UID 1000 is free: Ubuntu cloud/container bases can reserve it.
RUN useradd --create-home --shell /bin/bash --user-group lurix \
    && install -d -o lurix -g lurix /home/lurix/.config/tigervnc \
       /home/lurix/.config/gtk-3.0 /home/lurix/.config/xfce4/terminal \
       /home/lurix/.local/state/tigervnc /home/lurix/.cache \
    && install -d /usr/share/backgrounds/lurix /usr/share/doc/lurix/third-party \
    && if [ -f /usr/share/common-licenses/LGPL-2 ]; then \
         cp /usr/share/common-licenses/LGPL-2 /usr/share/doc/lurix/third-party/LGPL-2.0.txt; \
       fi

COPY docker/create-xfwm-theme.py /usr/local/sbin/lurix-create-xfwm-theme
RUN chmod 0755 /usr/local/sbin/lurix-create-xfwm-theme \
    && python3 /usr/local/sbin/lurix-create-xfwm-theme

COPY wallpaper/ /tmp/lurix-wallpaper/
RUN if [ -f /tmp/lurix-wallpaper/default.png ]; then \
      install -m 0644 /tmp/lurix-wallpaper/default.png /usr/share/backgrounds/lurix/default.png; \
    fi \
    && rm -rf /tmp/lurix-wallpaper

COPY docker/entrypoint.sh /usr/local/bin/lurix-entrypoint
COPY docker/vnc-supervisor.sh /usr/local/bin/lurix-vnc-supervisor
COPY docker/xstartup /usr/local/bin/lurix-xstartup
COPY docker/apply-theme.sh /usr/local/bin/lurix-apply-theme
COPY docker/install-hexface.sh /usr/local/sbin/lurix-install-hexface
COPY docker/renderer-report.sh /usr/local/bin/lurix-renderer-report
RUN chmod 0755 /usr/local/bin/lurix-entrypoint /usr/local/bin/lurix-vnc-supervisor \
      /usr/local/bin/lurix-xstartup /usr/local/bin/lurix-apply-theme \
      /usr/local/sbin/lurix-install-hexface /usr/local/bin/lurix-renderer-report

ARG INSTALL_HEXFACE=0
RUN if [ "$INSTALL_HEXFACE" = "1" ]; then /usr/local/sbin/lurix-install-hexface; \
    elif [ "$INSTALL_HEXFACE" != "0" ]; then echo "INSTALL_HEXFACE must be 0 or 1" >&2; exit 2; fi

WORKDIR /home/lurix
EXPOSE 6080
ENTRYPOINT ["/usr/local/bin/lurix-entrypoint"]
