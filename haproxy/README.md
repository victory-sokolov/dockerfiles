# HAProxy

Build and run the example HAProxy configuration:

```bash
docker build -t haproxy .
docker run --rm -p 80:80 -p 443:443 -p 127.0.0.1:1936:1936 \
  -e HAPROXY_STATS_PASSWORD='change-me' \
  -v /path/to/fullchain-and-key.pem:/usr/local/etc/haproxy/certs/example.com.pem:ro \
  haproxy
```

The PEM file must contain both the certificate chain and private key and be
readable by the container's `haproxy` user (uid 99). Replace the example
domain, backend servers and certificate path in `haproxy.cfg` before use.
`HAPROXY_STATS_PASSWORD` is required at runtime and is used for the `/stats`
endpoint.
