# CI images

Each directory here holds the Dockerfile for one CI image.

The images listed in `images.json` are built by the
`.github/workflows/ci-images.yml` workflow and published to the GitHub
Container Registry:

```
ghcr.io/apache/trafficserver-ci/<name>:<tag>
ghcr.io/apache/trafficserver-ci/<name>:<tag>-<commit>
```

for example `ghcr.io/apache/trafficserver-ci/fedora:45`. The `<tag>-<commit>`
form names the image built from that trafficserver-ci commit and does not
move.

- A pull request that touches a directory builds that image, without
  publishing it.
- A push to `main` builds and publishes the images whose directories changed.
- The workflow can be started by hand (Actions, CI Images, Run workflow) for
  a list of directories or for all of them. Check "no cache" to rebuild every
  layer from fresh base images, which picks up distro package updates.
  A manual run moves `<tag>` but does not change an existing `<tag>-<commit>`.

To publish a new image, add its directory to `images.json`. `platforms` lists
the architectures to build (`amd64`, `arm64`); each is built on a native
runner and the results are joined into one multi-architecture image.
