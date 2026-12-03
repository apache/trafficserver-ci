# syntax=docker/dockerfile:1

FROM debian:12

RUN <<EOF /bin/bash
  set -ex
  export DEBIAN_FRONTEND=noninteractive
  apt-get -y update
  apt-get -y install build-essential llvm ccache \
    make pkgconf bison flex g++ clang gettext libc++-dev autoconf automake \
    libtool autotools-dev git distcc file wget openssl hwloc intltool-debian \
    cmake ninja-build

  apt-get -y install libssl-dev libexpat1-dev \
    libpcre2-dev libpcre3-dev libcap-dev libhwloc-dev libunwind8 libunwind-dev zlib1g-dev \
    libmaxminddb-dev libjemalloc-dev libluajit-5.1-dev liblzma-dev \
    libhiredis-dev libncurses-dev libgeoip-dev libmagick++-dev \
    libcjose-dev libcjose0 libjansson-dev libzstd-dev liblz4-dev

  apt-get -y autoremove
  apt-get -y clean
EOF

# NuRaft needs CMake 3.26 or newer, which this distro does not package.
RUN <<EOF
  set -e
  cd /root

  if [ `uname -m` = "arm64" -o `uname -m` = "aarch64" ]; then
    arch="aarch64"
  else
    arch="x86_64"
  fi
  version=3.27.7
  installer="cmake-${version}-linux-${arch}.sh"

  wget https://github.com/Kitware/CMake/releases/download/v${version}/${installer}
  chmod +x ${installer}
  bash ${installer} --skip-license --prefix=/opt
  rm ${installer}
EOF

ARG PATH=/opt/bin:$PATH

# Install nuraft for the stek_share plugin. Distros, unfortunately, do not
# package these, so this has to be built by hand.
RUN <<EOF
  set -e

  # NuRaft is pinned so that upstream changes cannot break the image
  # build.
  git clone https://github.com/eBay/NuRaft.git
  cd NuRaft
  git checkout 46c73ad37cf5750342dd7b3b222422993f638251
  ./prepare.sh

  cmake \
    -B build \
    -G Ninja \
    -DCMAKE_INSTALL_PREFIX=/opt/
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

# We put our custom packages in /opt.
RUN <<EOF
  set -e
  mkdir -p /opt/bin
  chmod 755 /opt/bin
  echo 'PATH=/opt/bin:$PATH' | tee -a /etc/bash.bashrc
EOF
