# dcompose

A terminal UI for Docker and Docker Compose. See your containers, compose projects, logs,
stats and disk usage in one screen, and control them with single keys. Works on Linux, macOS
and Windows.

![dcompose touring its tabs: containers, details, compose, logs, stats, images, volumes, networks and disk](docs/demo.gif)

## Install

You need [Docker](https://docs.docker.com/get-docker/) installed and running. Then paste one line:

**macOS / Linux**

```sh
curl -fsSL https://raw.githubusercontent.com/Moabed21/dcompose/main/install.sh | sh
```

**Windows** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/Moabed21/dcompose/main/install.ps1 | iex
```

Other ways: download a file from [Releases](https://github.com/Moabed21/dcompose/releases),
or with Go installed: `go install github.com/Moabed21/dcompose@latest`.

## Use

```sh
dcompose
```

Press `?` on any tab to see its keys ([full list](docs/keys.md)). If you start it in a folder
with a compose file, that project is added automatically. To add another one:
`dcompose path/to/project`.

## What it does

- **Containers**: start, stop, restart, pause, kill, remove, open a shell, follow logs, open a
  published port in the browser.
- **Details**: why a container is unhealthy or keeps restarting: exit code, restarts,
  health checks, ports, mounts, limits and environment, in plain text.
- **Compose**: `up`, `down`, build, pull and restart a whole project or one service, and edit the
  compose file. Projects stay listed after `down`.
- **Logs**: live logs for one container or a whole project, with filter and export.
- **Stats**: CPU, memory, network and disk I/O for every running container.
- **Images, volumes, networks and disk**: see what takes space and clean it up, including the
  build cache.

Every destructive action asks for confirmation first.

<details>
<summary><b>Screenshots</b></summary>

| Containers | Container details |
|---|---|
| ![Container list with state, status, image, ports and project](docs/screenshots/01-containers.png) | ![Details view with image, limits, compose project, network and mounts](docs/screenshots/02-details.png) |
| **Compose project services** | **Live project logs** |
| ![Services of a compose project with their containers](docs/screenshots/04-services.png) | ![Aggregated logs of a whole compose project](docs/screenshots/05-logs.png) |
| **Resource usage** | **Disk usage** |
| ![CPU, memory, network and disk I/O per container](docs/screenshots/07-stats.png) | ![Disk usage by type with reclaimable space and largest volumes](docs/screenshots/11-disk.png) |

</details>

## If something doesn't work

- **"Cannot connect to the Docker daemon"**: dcompose uses the same Docker as your `docker`
  command, so first check that `docker ps` works. On macOS or Windows, start Docker Desktop.
- **"'compose' is not a docker command"**: install the Docker Compose plugin (it comes with
  Docker Desktop).
- **`dcompose: command not found` after installing**: open a new terminal. On Linux/macOS the
  installer tells you if you need to add a folder to your `PATH`.
- **Odd symbols or broken borders**: use a modern terminal, such as Windows Terminal on Windows.

## Development

Requires [Go](https://go.dev/dl/) 1.24 or newer.

```sh
make build      # build ./dcompose
make test       # unit tests
make it-test    # integration tests against a real Docker daemon
make dist       # build release archives for every platform into dist/
```

Pushing a tag such as `v1.2.0` publishes a release with files for every OS, then tests both
installers on Linux, macOS and Windows.

## License

[MIT](LICENSE)
