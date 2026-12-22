FROM alpine:3.25

RUN apk add --no-cache gdb libc6-compat libc-dev strace

WORKDIR /app

# Debugging image: run with --cap-add=SYS_PTRACE and the target PID namespace.
CMD ["sh"]
