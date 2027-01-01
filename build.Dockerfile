FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eu; \
    packages="ca-certificates clang-19 file git lld-19 llvm-19-dev make"; \
    for attempt in 1 2 3; do \
        rm -rf /var/lib/apt/lists/*; \
        if apt-get -o Acquire::Retries=3 update \
            && apt-get install -y --no-install-recommends $packages; then \
            rm -rf /var/lib/apt/lists/*; \
            exit 0; \
        fi; \
        echo "Package mirror attempt $attempt failed; retrying." >&2; \
        sleep 5; \
    done; \
    exit 1

COPY build-container.sh /usr/local/bin/build-klogsrv
RUN chmod +x /usr/local/bin/build-klogsrv

ENTRYPOINT ["/usr/local/bin/build-klogsrv"]
