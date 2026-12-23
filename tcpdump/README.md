# Notes

Use `tcpdump` to analyze network traffic of the container.

## Build Image

`docker build -t tcpdump .`

The image runs as the unprivileged `tcpdump` user. File capabilities allow packet capture with the default Docker capabilities. If you need promiscuous mode, run as root with `--user root --cap-add=NET_ADMIN`.

Run following command capture all network traffic from the specified container

`docker run --rm -v $(pwd):/dump --tty --net=container:<container-name> tcpdump tcpdump -v port 8080`
