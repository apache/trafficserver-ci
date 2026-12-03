#!/usr/bin/env bash
#
#  Licensed to the Apache Software Foundation (ASF) under one
#  or more contributor license agreements.  See the NOTICE file
#  distributed with this work for additional information
#  regarding copyright ownership.  The ASF licenses this file
#  to you under the Apache License, Version 2.0 (the
#  "License"); you may not use this file except in compliance
#  with the License.  You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS,
#  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#  See the License for the specific language governing permissions and
#  limitations under the License.

# Builds the Doxygen HTML API reference for the ATS checkout in the current
# directory into output/doxygen/<branch>. Run it in the ats/fedora image,
# which provides Doxygen, Graphviz, Java, PlantUML and the optional libraries
# the ci-fedora preset documents, such as the QUIC backend.

set -euo pipefail
set -x

: "${GITHUB_BRANCH:?set GITHUB_BRANCH to the branch being documented}"

export PATH=/opt/bin:$PATH

outdir="${PWD}/output/doxygen/${GITHUB_BRANCH}"

if ! grep -q ENABLE_DOXYGEN CMakeLists.txt; then
  echo "The doxygen target is not available on ${GITHUB_BRANCH}."
  exit 2
fi

rm -rf doxybuild
cmake -B doxybuild --preset ci-fedora -DENABLE_DOXYGEN=ON -DDOXYGEN_CHECK_ONLY=OFF
cmake --build doxybuild --target doxygen

rm -rf "${outdir}"
mkdir -p "${outdir}"
cp -a doxybuild/doc/doxygen/html/. "${outdir}/"
chmod -R u=rwX,g=rX,o=rX "${PWD}/output"
