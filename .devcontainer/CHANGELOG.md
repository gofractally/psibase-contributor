# 0.24

- [Mount repos from the host, and support psinet](https://github.com/gofractally/psibase-contributor/pull/58)
  - psibase is no longer stored in a docker volume. See "Upgrading from v0.23 or earlier" in the README before you upgrade
  - Adds `setup.sh`, which clones psibase and psinet into `repos/`. They are mounted at `/root/psibase` and `/root/psinet`. The container is not created without them
  - On a Mac, keeps the repos in docker volumes, because bind mounts are slow there. The existing psibase volume is reused
  - Adds `psibase.code-workspace`, which opens psibase and psinet together
  - Runs psinet's `env-setup.sh` when the container is created, like psibase's
  - VSCode only connects to a new container once its setup is finished
  - Adds `docker-compose.local.yml` for personal mounts and settings
  - Moves the repo-specific VSCode extensions to each repo's `.vscode/extensions.json`
  - Pins the rust-analyzer extension to a version that matches the image
  - `PSIBASE_CA` is now a directory
  - Raises the size limits of ccache (from 5 GB) and sccache (from 10 GB) to 20 GB each
- [Remove psibase clone from contributor image](https://github.com/gofractally/image-builders/pull/98)
  - adds brotli, lsof, rsync
  - moves the compiler caches to `/caches`
- [Install Chrome in contributor image](https://github.com/gofractally/image-builders/pull/99)
  - adds google-chrome-stable, and sets `CHROME` to a wrapper that lets it run as root

# 0.23

- [Install cargo-hakari 0.9.39 in Ubuntu builder images](https://github.com/gofractally/image-builders/pull/97)
  - adds cargo-hakari 0.9.39

# 0.22

- [Restore mkcert service with psibase.localhost certs and set PSIBASE_CA](https://github.com/gofractally/psibase-contributor/pull/56)
- [Read secrets from `.devcontainer/.env`, and stop overwriting it on macOS](https://github.com/gofractally/psibase-contributor/pull/56)
  - Removes `GH_TOKEN` from `docker-compose.yml`; set it in `.env` instead

# 0.21

- [Build every builder with g++ 15](https://github.com/gofractally/image-builders/pull/96)
  - g++-13 -> g++-15

# 0.20

- [Mega toolchain update](https://github.com/gofractally/image-builders/pull/95)
  - clang-format 18 -> 21
  - clangd 18 -> 21
  - adds g++-13
  - clang-18 -> clang-21
  - libclang-18-dev -> libclang-21-dev
  - lld-18 -> lld-21
  - llvm-18 -> llvm-21
  - wasi-sdk 24 -> 29
  - apt binaryen -> binaryen 133 (pinned)
  - rust 1.90.0 -> 1.100.0
  - Use ninja cmake generator by default

# 0.19

- [Bump Node to v24.22.1 (Node2Shell, CVE-2026-111497)](https://github.com/gofractally/image-builders/pull/91)
- [Bake Playwright Chromium/WebKit into Ubuntu builders](https://github.com/gofractally/image-builders/pull/93)

# 0.18

- [Update node, npm and yarn versions](https://github.com/gofractally/image-builders/pull/87)
- [Pin builder images to rust 1.98](https://github.com/gofractally/image-builders/pull/88)
- [Remove mkcert service and sslip.io certs](https://github.com/gofractally/psibase-contributor/pull/52)

# 0.17

- [Add GH CLI](https://github.com/gofractally/image-builders/pull/80)
- [Add cursor agent CLI](https://github.com/gofractally/image-builders/pull/81)
- [Environment variable cleanup](https://github.com/gofractally/psibase-contributor/pull/50)
  - Removes deprecated `VITE` variables
  - Adds `GH_TOKEN` for use with GH CLI

# 0.16

- [Support an external agent-config repo](https://github.com/gofractally/psibase-contributor/pull/49)

# 0.15

- [Add clangd-18](https://github.com/gofractally/image-builders/pull/73)
- [Update cargo-generate to latest: 0.23.5](https://github.com/gofractally/image-builders/pull/75)
- [Adds direnv for dynamic PATH variable configuration](https://github.com/gofractally/image-builders/pull/74)
- [Map a port range, rather than only 8080](https://github.com/gofractally/psibase-contributor/pull/48/commits/62989402ebe22182d1afec974759a960625b8408)
- [Replace external post-create script with env-setup.sh script from within psibase](https://github.com/gofractally/psibase-contributor/pull/48/commits/8b678406be98c1e86a93c95144e1c5fd1657f36b)
- [Add a volume to persist cursor metadata](https://github.com/gofractally/psibase-contributor/pull/48/commits/e3350515ad11a2beaa98eebede3207ccd48f6364)

# 0.14

- [Adds clangd extension](https://github.com/gofractally/psibase-contributor/pull/38)

# 0.13

- [Updates to the latest builder image that adds zlib](https://github.com/gofractally/image-builders/pull/72)

# 0.12

- [Update to the latest builder image that adds softhsm2](https://github.com/gofractally/image-builders/pull/70)

# 0.11

- Update install path for [Yarn PnP editor SDKs for VSCode](https://yarnpkg.com/getting-started/editor-sdks) in devcontainer `postCreateCommand` to restore VSCode DX after `services` directory was renamed to `packages`

# 0.10

- Install [Yarn PnP editor SDKs for VSCode](https://yarnpkg.com/getting-started/editor-sdks) in devcontainer `postCreateCommand` to restore VSCode DX

# 0.9

- [Switch rust-tools to 1.86.0 to support async-graphql@7.0.17](https://github.com/gofractally/image-builders/pull/69)
- [Remove deprecated twxs.cmake extension](https://github.com/gofractally/psibase-contributor/pull/37)

# 0.8

- [added ZipFS extension to restore VS Code DX](https://github.com/gofractally/psibase-contributor/pull/36/commits/0004449ceef6a560eb5cd24969ae1647d0ebf7e5)

# 0.7

- [Upgrade yarn to v4 and downgrade cargo-component to 0.15.0](https://github.com/gofractally/image-builders/pull/65)
- [Pin rust at v1.85](https://github.com/gofractally/image-builders/pull/66)

# 0.6

- [Downgrading yarn back to v1.22.22 (classic)](https://github.com/gofractally/image-builders/pull/64)
- [Set HOST_IP environment variable correctly on Mac](https://github.com/gofractally/image-builders/pull/59)

# 0.5

- [Upgrading yarn to Berry (4.9.1)](https://github.com/gofractally/image-builders/pull/60)
- [Lock cargo-component to v0.20.0 to avoid adapter issues on Apple Silicon](https://github.com/gofractally/image-builders/pull/60)
- [Fix default config dir](https://github.com/gofractally/image-builders/pull/58)
- [Add cargo-generate](https://github.com/gofractally/image-builders/commit/54c67673de1b230a5087ad6cfd3eefcfe5160377)

# 0.4

- [Remove old dashboard from images](https://github.com/gofractally/image-builders/pull/53)
- [Update cargo-component to v0.21.1](https://github.com/gofractally/image-builders/pull/55)
- [Update boost to v1.87.0](https://github.com/gofractally/image-builders/pull/54)
- [Set cargo-component cache dir](https://github.com/gofractally/image-builders/pull/56)

# 0.3

- Added cargo-generate v0.22.0
- Adds support for mdbook-tabs
- removes wasm32-wasi target
- Updates boost in Ubuntu 22.04 from 1.81->1.83
