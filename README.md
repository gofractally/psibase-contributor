# Psibase-contributor

This tool is primarily for developers who:

1. Are working on core psibase services or system (Contributing directly to the `psibase` monorepo), or on the apps and network definition in `psinet`
2. Are using VSCode (or Cursor, Windsurf, or another fork) as their IDE
3. Want to build psibase/psidk/psinode from source, rather than use the precompiled binaries

# Features

The environment in the container set up for you by this tool has many helpful features that simplify the development of Psibase services. Regardless of what VSCode extensions you have locally installed, this development environment is opinionated and will install several VSCode extensions into the container for you. These extensions are for:

* Language support, auto-formatting, intellisense, refactoring tools (C++, Rust, Javascript, Typescript, Markdown)
* Showing custom build buttons in the VSCode status bar
* Version control tools: checking git history, blames, diffs, commit IDs, branch diagrams, etc.

# Prerequisites

1. VSCode installed on your development PC
2. git installed & configured on your development PC
3. Microsoft's [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) VSCode extension has been installed
4. On Windows, clone this repo inside WSL2 (e.g. in `~`), not on your Windows drive. Builds in the container are very slow on files from a Windows drive.

# How to use

1. Clone this psibase-contributor repo to your development PC, and run its setup script, which clones psibase and psinet into `repos/`:

   ```bash
   git clone https://github.com/gofractally/psibase-contributor.git
   cd psibase-contributor
   ./setup.sh
   ```

   psinet and some of its submodules are private repos, so your git needs access to them.

   On a Mac, `setup.sh` configures a docker volume for each repo instead, and the repos are cloned when the container is created. See [Mac](#mac).

2. Open this repo in VSCode
3. Execute the VSCode command to relaunch this repository inside a Docker container <br/> ![Reopen in Container](/img/build-command.png)

   VSCode connects once the container's setup is finished. On a Mac, that takes longer the first time, because the repos are cloned then.

4. Open the `psibase.code-workspace` file and click "Open Workspace". This opens psibase and psinet together. On later launches, you can open the workspace directly from VSCode's list of recent workspaces.
5. Install the extensions that VSCode recommends for the workspace. Each repo lists its own in `.vscode/extensions.json`.
6. When VSCode asks whether to use the workspace's TypeScript version, click "Allow". Otherwise, TypeScript linting will not work. VSCode should remember this setting on subsequent launches. If you missed the prompt, execute the "TypeScript: Select TypeScript Version..." command and select "Use Workspace Version".
7. Run a full build by clicking the "psibase: Build" button in the status bar at the bottom of the window in VSCode

## Note on HTTPS

The `mkcert` service generates a TLS certificate for `psibase.localhost` and `*.psibase.localhost` the first time the container is built. The certificate, key, and root CA are written to `local-certs/` in this repo, which is mounted at `/root/certs` in the container.

To run psinode over https, specify the TLS-related options, e.g.:

```
listen = https://0.0.0.0:8080
tls-cert = /root/certs/psibase.localhost+1.pem
tls-key = /root/certs/psibase.localhost+1-key.pem
```

Then access the node at `https://psibase.localhost:8080` and its apps at `https://*.psibase.localhost:8080`.

`PSIBASE_CA` is set to `/root/certs` in the container, so the `psibase` CLI trusts the node's certificate without extra flags. The psinet scripts also use it to sign certificates for their own nodes.

Make sure to install the root cert located in this repo at `local-certs/rootCA.pem` (`local-certs/rootCA.pem.crt` for Windows users) as a *Trusted Root Certificate Authority* to ensure your browser doesn't complain about invalid certs when accessing psinode over https.

## Development workflow

In general, your workflow will be to open this psibase contributor repo, relaunch it inside a container, do all develoment activities, commit/push from within the VSCode-integrated bash terminal, close VSCode when finished (this closes the container. All work is saved in `repos/` on your development PC, or in docker volumes on a Mac).

## Building & Launching a Local Network

Within the container, you should have some items in the toolbar to help you build and launch the chain. These toolbar buttons are defined in `.vscode/tasks.json` and they reference bash scripts found in `.editor-shared/scripts/`. 

## Secrets

Secrets are provided to the container through `.devcontainer/.env`, which is gitignored. Don't add them to `docker-compose.yml`. For example:

```
GH_TOKEN=<github token for the gh CLI>
CURSOR_API_KEY=<cursor api key>
```

On macOS, `.devcontainer/custom-env.sh` also writes `MAC_GW_IP` to this file on each launch. It only replaces that one line, so your other variables are preserved.

## Personal mounts and settings

Use `.devcontainer/docker-compose.local.yml` for anything only you need, such as mounting more repos. It is gitignored, created the first time you open the container, and merged on top of `docker-compose.yml`. For example:

```yaml
services:
  psibase:
    volumes:
      - /path/on/host/my-repo:/root/my-repo
```

Rebuild the container after changing it. To add these repos, or this one (`"path": "."`), to your VSCode workspace, copy `psibase.code-workspace` to `psibase.local.code-workspace`, which is also gitignored, and add them to `folders`. Cursor keeps a separate chat history for each workspace file, so choose one and keep using it.

This file can't add [dev container features](https://containers.dev/features), and there is no gitignored alternative. To use one, add it to `devcontainer.json` and leave that change uncommitted.

## Optional agent config repo

If you want to reuse agent configurations from another repository:

1. In `.devcontainer/docker-compose.local.yml`, set `AGENT_CONFIG_REPO_URL=https://github.com/owner/repo.git` in the `environment` of the `psibase` service. The specified repo should contain `.cursor/`, `.claude/`, etc. configuration directories with rules/skills and other agent configurations.
2. Rebuild the devcontainer.
3. When the container is created, the repository will be cloned into `/root/agent-config` if not already present.
4. Then you can symlink your agent config into the root of the `psibase` clone (`/root/psibase`) or to wherever is needed for your workflow.

# Development data location

Source code and build files are stored in `repos/` on your development PC, and mounted in the container at `/root/psibase` and `/root/psinet`. This repo is mounted at `/workspaces/psibase-contributor`. The compiler caches are stored in a named docker volume, mounted at `/caches`.

VSCode's file explorer hides `repos/` when you open this directory on its own, because `psibase.code-workspace` shows each clone as its own folder. The setting is `files.exclude` in `.vscode/settings.json`.

The container runs as root, so on Linux the files it creates in `repos/` are owned by root on your development PC.

## Mac

On a Mac, builds are slow in directories that are mounted from the host. So `setup.sh` keeps each repo in a named docker volume instead, mounted at the same path in the container. As in earlier versions, you can't browse the repos from macOS. The volumes are configured in `.devcontainer/docker-compose.local.yml`.

If you use git worktrees, create them in a volume too, not in a directory that is mounted from your Mac.

## psinet worktrees

`setup-psinet.sh` installs a git hook in your psinet clone, which fetches the submodules of every worktree you create with `git worktree add`. Each worktree has its own copy of the submodules, about 740 MB.

## Upgrading from v0.23 or earlier

### Mac

Your existing volume is reused, including its branches, stashes and uncommitted changes. Just rebuild the container, which also clones psinet. The compiler caches are now in `/caches`, so you can delete `/root/psibase/.caches` to free up space.

### Linux and Windows

Earlier versions stored the psibase clone in a named docker volume. Upgrading does not delete that volume, but no longer mounts it. To keep its branches, stashes and uncommitted changes, copy it to `repos/psibase` before running `setup.sh`. From this directory on your development PC, with the container stopped:

```bash
mkdir -p repos
docker run --rm \
  -v "$(basename "$PWD")_devcontainer_psibase-contributor:/old:ro" \
  -v "$PWD/repos:/repos" \
  ghcr.io/gofractally/psibase-contributor:b67233f9a2037452b1d9e3bbebdd6c3c2530f837 \
  rsync -a --exclude=/build --exclude=/.caches --exclude=target /old/ /repos/psibase/
./setup.sh   # clones psinet
```

If the copy comes out empty, use `docker volume ls` to check the name of your volume. Delete the old volume once you have checked the copy.

# Updating

Occasionally, you should use `git pull` in your `psibase-contributor` directory on your host machine in order to pull the latest changes to the build environment or external tooling. After updating `psibase-contributor`, you should run `Rebuild Without Cache and Reopen in Container` when relaunching your container in order to load the changes into your development environment.

# Troubleshooting

## Windows memory/CPU consumption

If you're on Windows, using Docker Desktop with WSL2, it is likely that the WSL2 process will chew up an enormous amount of memory on your PC. This is [a known issue](https://github.com/microsoft/WSL/issues/8725) with Docker Desktop with WSL2 on Windows. Another related issue is the overconsumption of CPU during builds, especially if you are using multiple psibase-contributors or parallel builds.

The solution is simply to:
1. Shut down docker desktop
2. Run `wsl --shutdown` from a command prompt
3. Create a `.wslconfig` file in `%userprofile%` if it doesn't exist
4. Add the following config to the `.wslconfig` file (Change the numbers to suitable limits depending on your host machine specs)
```
[wsl2]
memory=12GB
processors=8
```
5. That's it. Save the file and restart Docker Desktop, and now WSL2 is limited to only consume a maximum of 12GB memory and may only use 8 CPU cores. If you encounter any hang-ups or freezes when building, try bumping the memory limit higher.

### Mac disk space issue

There are max volume size limits in Docker Desktop for Mac configurable in the `Settings > Resources` tab. Building psibase from source requires a large amount of disk space for all the various artifacts that are produced, so if you have disk space problems, this is where you can go to bump up the volume size limits.
