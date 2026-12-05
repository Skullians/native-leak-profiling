# syntax=docker/dockerfile:1
#
# Copyright (c) 2021 Matthew Penner
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
#

FROM debian:bookworm-slim AS builder

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential ca-certificates git autoconf

RUN --mount=type=bind,source=scripts/build/jemalloc.sh,target=/tmp/build.sh \
    bash /tmp/build.sh
# Adapted from https://github.com/pterodactyl/yolks/blob/master/java/17/Dockerfile
FROM --platform=$TARGETOS/$TARGETARCH azul/zulu-openjdk-debian:17-latest

LABEL       author="Matthew Penner" maintainer="matthew@pterodactyl.io"

LABEL       org.opencontainers.image.source="https://github.com/pterodactyl/yolks"
LABEL       org.opencontainers.image.licenses=MIT

# Changes made here:
# - Copied jeprof from builder and added graphviz and binutils (dependencies of jeprof), avoiding libjemalloc-dev bloat
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install -y --no-install-recommends procps graphviz binutils curl ca-certificates tar fontconfig libfreetype6 tzdata iproute2 numactl libstdc++6 && \
    useradd -d /home/container -m container && \
    test -n "$JAVA_HOME" && mkdir -p /opt/java && ln -sfn "$JAVA_HOME" /opt/java/openjdk

USER container
ENV USER=container \
    HOME=/home/container

WORKDIR /home/container/

# Changes: Copy compiled libjemalloc.so file to final image.
COPY --from=builder /usr/local/lib/libjemalloc.so* /usr/local/lib/
COPY --from=builder /usr/local/bin/jeprof /usr/local/bin/jeprof
COPY scripts/jemalloc.sh /entrypoint.sh

CMD ["/bin/bash", "/entrypoint.sh"]
