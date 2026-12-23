# Android Studio with VNC

The image contains Android Studio, the Android SDK command-line tools and an
XFCE desktop exposed through TigerVNC on port 5901. It targets Linux amd64; on
ARM hosts build or run with `--platform linux/amd64`.

```bash
docker build --platform linux/amd64 -t android-studio .
docker run --rm --platform linux/amd64 -p 127.0.0.1:5901:5901 \
  -e VNC_PASSWORD='change-me' android-studio
```

Connect a VNC client to `127.0.0.1:5901` and enter the value of
`VNC_PASSWORD`. The port maps to the unprivileged `android` user's desktop.
