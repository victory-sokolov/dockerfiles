FROM alpine:3.23
RUN apk add --no-cache py3-img2pdf
WORKDIR /workspace
USER 1000:1000
ENTRYPOINT ["img2pdf"]
