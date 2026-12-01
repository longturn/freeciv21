# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors
# SPDX-FileCopyrightText: XHawk87 <hawk87@hotmail.co.uk>

# Build stage
FROM debian:stable-20260406-slim

ARG CMAKE_BUILD_TYPE=Debug
ARG DEBIAN_FRONTEND=noninteractive

# Build dependencies
RUN bash <<'END_RUN'
set -e

deps=(
    clang
    clang-format-17
    clang-tidy
    clang-tools
    cmake
    g++
    gettext
    git
    libkf6archive-dev
    liblua5.3-dev
    libsdl2-mixer-dev
    libsqlite3-dev
    python3
    python3-sphinx
    qt6-base-dev
    qt6-multimedia-dev
    qt6-svg-dev
    zlib1g-dev
    ninja-build
)
if [[ ${CMAKE_BUILD_TYPE} == "Debug" ]]; then
  deps+=(
      libunwind-dev
      libdw-dev
  )
fi
apt-get update && apt-get install -y --no-install-recommends "${deps[@]}"
rm -rf /var/lib/apt/lists/*
groupadd --system freeciv21
useradd --create-home --home-dir /home/freeciv21 \
        --system --gid freeciv21 \
        --shell /usr/sbin/nologin freeciv21
END_RUN

ENTRYPOINT ["/bin/bash"]
