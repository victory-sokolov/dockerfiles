FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    ANDROID_SDK_ROOT=/usr/local/android-sdk \
    ANDROID_STUDIO_VERSION=2024.2.1.11 \
    ANDROID_CMDLINE_TOOLS_VERSION=9477386

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    wget unzip git \
    openjdk-17-jdk \
    lib32z1 lib32ncurses6 lib32stdc++6 libglu1-mesa \
    xvfb xfce4 xfce4-goodies \
    tigervnc-standalone-server tigervnc-tools novnc \
    python3 python3-pip \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash android \
    && mkdir -p /home/android/.vnc \
    && printf '#!/bin/sh\nexec startxfce4\n' > /home/android/.vnc/xstartup \
    && chmod +x /home/android/.vnc/xstartup \
    && chown -R android:android /home/android

# Download and install Android Studio
RUN wget -q "https://redirector.gvt1.com/edgedl/android/studio/ide-zips/${ANDROID_STUDIO_VERSION}/android-studio-${ANDROID_STUDIO_VERSION}-linux.tar.gz" -O /tmp/android-studio.tar.gz \
    && mkdir -p /opt/android-studio \
    && tar -xzf /tmp/android-studio.tar.gz -C /opt/android-studio --strip-components=1 \
    && rm /tmp/android-studio.tar.gz

# Add Android Studio to PATH
ENV PATH="$PATH:/opt/android-studio/bin" \
    HOME=/home/android

# Install Android SDK command-line tools
RUN mkdir -p "$ANDROID_SDK_ROOT" \
    && wget -q "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS_VERSION}_latest.zip" -O /tmp/commandlinetools.zip \
    && unzip -q /tmp/commandlinetools.zip -d "$ANDROID_SDK_ROOT" \
    && rm /tmp/commandlinetools.zip \
    && chown -R android:android "$ANDROID_SDK_ROOT"

USER android

# Install essential Android SDK packages
RUN yes | "$ANDROID_SDK_ROOT/cmdline-tools/bin/sdkmanager" --sdk_root="$ANDROID_SDK_ROOT" --licenses \
    && yes | "$ANDROID_SDK_ROOT/cmdline-tools/bin/sdkmanager" --sdk_root="$ANDROID_SDK_ROOT" --install "platform-tools" "platforms;android-33" "build-tools;33.0.0"

# Expose VNC port
EXPOSE 5901

# Start VNC and Android Studio. Provide VNC_PASSWORD at runtime.
CMD ["/bin/bash", "-c", "set -euo pipefail; : \"${VNC_PASSWORD:?Set VNC_PASSWORD at runtime}\"; printf '%s' \"$VNC_PASSWORD\" | tigervncpasswd -f > \"$HOME/.vnc/passwd\"; chmod 600 \"$HOME/.vnc/passwd\"; tigervncserver :1 -localhost no -geometry 1600x900 -depth 24; export DISPLAY=:1; exec /opt/android-studio/bin/studio.sh"]
