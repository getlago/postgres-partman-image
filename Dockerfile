FROM postgres:15.20-alpine

# Bump the version and the commit together. git checks the commit hash, so
# the source is verified without a separate checksum.
ENV PARTMAN_VERSION="v5.4.0"
ENV PARTMAN_COMMIT="56a81503994ec5b22eb255f0d97af9fe6d11c4b5"

RUN apk add --no-cache --virtual .fetch-deps git gcc make musl-dev \
  # Fetch the pinned commit of the release tag
  && git init -q /usr/src/pg_partman \
  && cd /usr/src/pg_partman \
  && git fetch -q --depth 1 https://github.com/pgpartman/pg_partman.git "${PARTMAN_COMMIT}" \
  && git checkout -q FETCH_HEAD \
  && test "$(git rev-parse HEAD)" = "${PARTMAN_COMMIT}" \
  # Build and install. with_llvm=no: the base image has no clang for the JIT bitcode
  && make with_llvm=no \
  && make with_llvm=no install \
  # Cleanup the source and build dependencies
  && cd / \
  && rm -rf /usr/src/pg_partman \
  && apk del .fetch-deps
