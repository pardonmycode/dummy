# Linux with the Flutter version from CI, for the golden images in
# test/goldens. Built and used by tool/update_goldens.sh.
FROM ubuntu:24.04

ARG FLUTTER_VERSION
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git /opt/flutter
ENV PATH=/opt/flutter/bin:$PATH
RUN git config --global --add safe.directory '*' \
 && flutter --disable-analytics \
 && flutter precache --universal
