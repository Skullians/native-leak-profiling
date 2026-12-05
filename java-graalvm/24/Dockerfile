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

FROM ghcr.io/graalvm/jdk-community:24-ol9 AS builder

RUN microdnf install -y epel-release && \
    microdnf install -y gcc gcc-c++ make git autoconf tar && \
    microdnf clean all

RUN --mount=type=bind,source=scripts/build/jemalloc.sh,target=/tmp/build.sh \
    bash /tmp/build.sh

# Adapted from https://github.com/trenutoo/pterodactyl-images/blob/main/java-graalvm/24/Dockerfile
FROM --platform=$TARGETOS/$TARGETARCH ghcr.io/graalvm/jdk-community:24-ol9

LABEL author="Softwarenoob" maintainer="admin@softwarenoob.com"
LABEL org.opencontainers.image.source="https://github.com/Software-Noob/pterodactyl-images"
LABEL org.opencontainers.image.licenses=MIT

RUN microdnf install -y epel-release && \
    microdnf install -y procps-ng curl graphviz binutils ca-certificates tar fontconfig tzdata iproute freetype libstdc++ numactl glibc-langpack-en && \
    microdnf clean all && \
    adduser --home-dir /home/container container && \
    test -n "$JAVA_HOME" && mkdir -p /opt/java && ln -sfn "$JAVA_HOME" /opt/java/openjdk

USER container
ENV USER=container \
    HOME=/home/container

WORKDIR /home/container/

COPY --from=builder /usr/local/lib/libjemalloc.so* /usr/local/lib/
COPY --from=builder /usr/local/bin/jeprof /usr/local/bin/jeprof
COPY scripts/jemalloc.sh /entrypoint.sh
COPY scripts/graalvm-eol.sh /graalvm-eol.sh

CMD ["/bin/bash", "/graalvm-eol.sh"]
