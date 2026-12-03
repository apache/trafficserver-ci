FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

RUN <<EOF
    set -eux

    apt-get update

    apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        ninja-build \
        ccache \
        pkgconf \
        bison \
        flex \
        gettext \
        autoconf \
        automake \
        autotools-dev \
        libtool \
        clang \
        clang-tools \
        clang-tidy \
        llvm \
        lld \
        libc++-dev \
        libclang-rt-dev \
        cppcheck \
        abigail-tools \
        git \
        distcc \
        file \
        wget \
        ca-certificates \
        openssl \
        hwloc \
        intltool-debian \
        sudo \
        libssl-dev \
        libjitterentropy3-dev \
        libexpat1-dev \
        libpcre2-dev \
        libcap-dev \
        libhwloc-dev \
        libunwind-dev \
        zlib1g-dev \
        libzstd-dev \
        libjemalloc-dev \
        libluajit-5.1-dev \
        liblzma-dev \
        libhiredis-dev \
        libbrotli-dev \
        libncurses-dev \
        libgeoip-dev \
        libmagick++-dev \
        libmaxminddb-dev \
        libcjose-dev \
        libjansson-dev \
        libzstd-dev \
        liblz4-dev

    apt-get clean
    rm -rf /var/lib/apt/lists/*
EOF

# Older ATS branches require PCRE1, which Ubuntu 26.04 no longer packages.
RUN <<EOF
  set -eux

  cd /tmp
  wget -O pcre-8.45.tar.gz https://downloads.sourceforge.net/project/pcre/pcre/8.45/pcre-8.45.tar.gz
  echo "4e6ce03e0336e8b4a3d6c2b70b1c5e18590a5673a98186da90d4f33c23defc09  pcre-8.45.tar.gz" | sha256sum -c -
  tar -xzf pcre-8.45.tar.gz
  cd pcre-8.45
  ./configure --prefix=/usr/local --enable-jit --enable-utf --enable-unicode-properties
  make -j$(nproc)
  make check
  make install
  ldconfig
  cd /tmp
  rm -rf pcre-8.45 pcre-8.45.tar.gz
EOF

# We put our custom packages in /opt.
RUN install -d -m 0755 /opt/bin

ENV PATH="/opt/bin:${PATH}"

# Install nuraft for the stek_share plugin. Distros, unfortunately, do not
# package these, so this has to be built by hand.
#
# NuRaft asks CMake for a static OpenSSL. On Ubuntu 26.04, OpenSSL 3.5 lists
# "-lz" in the static half of its pkg-config file, so FindOpenSSL resolves zlib
# as well, and it does so while restricted to static libraries. That puts libz.a
# into the link of NuRaft's own shared library. Ubuntu does not build libz.a with
# -fPIC, which amd64 rejects in a shared object:
#
#   relocation R_X86_64_PC32 against symbol `z_errmsg' can not be used when
#   making a shared object; recompile with -fPIC
#
# arm64 tolerates the same archive, so this only fails on amd64. Naming the
# shared OpenSSL libraries keeps FindOpenSSL out of its static path, which drops
# the zlib, jitterentropy, and zstd dependencies entirely. Ubuntu 22.04 and
# 24.04 are unaffected because their OpenSSL does not list "-lz".
RUN <<EOF
  set -e

  OPENSSL_LIBDIR=$(pkg-config --variable=libdir openssl)

  # NuRaft is pinned so that upstream changes cannot break the image
  # build.
  git clone https://github.com/eBay/NuRaft.git
  cd NuRaft
  git checkout 46c73ad37cf5750342dd7b3b222422993f638251
  ./prepare.sh

  cmake \
    -B build \
    -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/opt/ \
    -DOPENSSL_SSL_LIBRARY=${OPENSSL_LIBDIR}/libssl.so \
    -DOPENSSL_CRYPTO_LIBRARY=${OPENSSL_LIBDIR}/libcrypto.so \
    -DOPENSSL_INCLUDE_DIR=/usr/include
  cmake --build build
  cmake --install build
  cd ../
  rm -rf NuRaft
EOF

# Add the CI's test user. N.B: 1200 is the uid that our jenkins user is
# configured with, so that has to be used. Otherwise there will be permissions
# issues.
ARG username=jenkins
ARG uid=1200
RUN <<EOF
  set -e
  useradd \
    --home-dir /home/${username} \
    --groups users,sudo \
    --uid ${uid} \
    --shell /bin/bash \
    --create-home \
    ${username}
  echo "${username} ALL=(ALL:ALL) NOPASSWD:ALL" >> /etc/sudoers
  chown -R ${username} /home/${username}
EOF
