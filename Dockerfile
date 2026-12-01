# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors
# SPDX-FileCopyrightText: XHawk87 <hawk87@hotmail.co.uk>

ARG BUILDER_IMAGE=builder_local

# Build stage
FROM debian:stable-20260406-slim AS builder_local

ARG BUILD_TYPE=Debug
ARG DEBIAN_FRONTEND=noninteractive

# Copy sources from build context (Dockerfile placed at repo root)
COPY . /usr/src/freeciv21

WORKDIR /usr/src/freeciv21

# Build dependencies
RUN bash <<'END_RUN'
set -e

deps=(
    cmake
    g++
    python3
    qt6-base-dev
    libkf6archive-dev
    liblua5.3-dev
    libsqlite3-dev
    gettext
    zlib1g-dev
    ninja-build
)
if [[ "$BUILD_TYPE" == "Debug" ]]; then
  deps+=(
      libunwind-dev
      libdw-dev
  )
fi
apt-get update && apt-get install -y --no-install-recommends "${deps[@]}"
rm -rf /var/lib/apt/lists/*
build_opts=(
    -DFREECIV_ENABLE_TOOLS=OFF
    -DFREECIV_ENABLE_SERVER=ON
    -DFREECIV_ENABLE_CLIENT=OFF
    -DFREECIV_ENABLE_NLS=OFF
    -DFREECIV_DOWNLOAD_FONTS=0
    -DCMAKE_BUILD_TYPE=${BUILD_TYPE}
    -DCMAKE_C_FLAGS_DEBUG="-Og -ggdb"
    -DCMAKE_CXX_FLAGS_DEBUG="-Og -ggdb"
)
cmake . -B build -G Ninja "${build_opts[@]}"
cmake --build build
cmake --build build --target install
END_RUN

FROM ${BUILDER_IMAGE} AS builder

# Runtime stage
FROM debian:stable-20260406-slim

ARG DEBIAN_FRONTEND=noninteractive
ARG BUILD_TYPE=Debug
ARG UID=556
ARG GID=${UID}

# Copy installed files from builder
COPY --from=builder /usr/bin/freeciv21-server /usr/bin/freeciv21-server
COPY --from=builder /usr/share/freeciv21 /usr/share/freeciv21

# Minimal runtime deps
RUN bash <<'END_RUN'
set -e
deps=(
    libqt6gui6
    libkf6archive6
    liblua5.3-0
    libreadline8t64
    libqt6network6
    luarocks
    lua5.3
    liblua5.3-dev
    libsqlite3-dev
    libpq-dev
    build-essential
    pkg-config
)
if [[ "$BUILD_TYPE" == "Debug" ]]; then
  deps+=(
      libdw-dev
      gdb
  )
fi
apt-get update && apt-get install -y --no-install-recommends "${deps[@]}"
rm -rf /var/lib/apt/lists/*
mkdir -p /usr/local/share/freeciv21
groupadd --system --gid ${GID} freeciv21
useradd --create-home --home-dir /home/freeciv21 \
        --system --uid ${UID} --gid freeciv21 \
        --shell /usr/sbin/nologin freeciv21
chown freeciv21:freeciv21 /home/freeciv21
eval $(luarocks path --bin --lua-version 5.3)
luarocks --lua-version 5.3 install md5 1.3-1
luarocks --lua-version 5.3 install luasql-sqlite3 2.8.0-1
luarocks --lua-version 5.3 install luasql-postgres 2.8.0-1 \
    PGSQL_INCDIR=/usr/include/postgresql PGSQL_LIBDIR=/usr/lib
END_RUN

EXPOSE 5556/tcp

USER freeciv21
WORKDIR /home/freeciv21

ENTRYPOINT ["/usr/bin/freeciv21-server"]
