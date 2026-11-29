# dcompose keys

Press `?` inside dcompose to see the keys for the tab you're on. This page lists them all.

**Everywhere**

| Key                     | Action                                  |
|-------------------------|-----------------------------------------|
| `1`–`8`, `tab`/`shift+tab` | switch tab (or click it)             |
| `↑↓` / `j k`, `pgup/pgdn`, `g/G` | move                           |
| `/`                     | filter the current list (`esc` clears)  |
| `R`                     | refresh now (auto-refresh every 3s)     |
| `T`                     | output of the current/last background task |
| `?`                     | help                                    |
| `q` / `ctrl+c`          | quit                                    |

**Containers & Stats**

| Key   | Action                         | Key       | Action                 |
|-------|--------------------------------|-----------|------------------------|
| `s`   | start / unpause                | `e`       | open a shell (bash or sh) |
| `S`   | stop                           | `i` / `I` | details / raw inspect JSON |
| `r`   | restart                        | `l`/`enter` | follow logs          |
| `w`   | open a published port in the browser | | |
| `p`   | pause / unpause                | `a`       | all / running only (Containers) |
| `K`   | kill (confirms)                | `P`       | prune stopped (Containers, confirms) |
| `d`   | force remove (confirms)        | `o`       | cycle sort (Stats)     |

**Compose** (project list, and per service after `enter`)

| Key       | Action                          | Key   | Action                         |
|-----------|---------------------------------|-------|--------------------------------|
| `enter`   | open project / list services    | `b/B` | build / build `--no-cache`     |
| `u` / `U` | `up -d` / `up -d --build`       | `P`   | pull images                    |
| `s` / `S` | start / stop                    | `L`   | aggregated project logs        |
| `r` / `p` | restart / pause                 | `c`   | show resolved compose config   |
| `d` / `D` | `down` / `down --volumes`       | `o`   | add a project from a path      |
| `esc`     | back to the project list        | `x`   | forget a project that is down  |
| `E`       | edit the compose file, then validate it | |                          |

In the services view, `d` removes the selected service's containers, and `e` `i` `I` `w` `l`
`K` work on its container just like in the Containers tab.

`E` uses `$VISUAL` or `$EDITOR`, falling back to `nano`/`vim`/`vi` (Notepad on Windows). For a
graphical editor, make it wait until the file is closed, for example `EDITOR="code --wait"`.

**Logs**: `[` `]` or `←` `→` switch source · `f` follow · `w` wrap · `t` timestamps ·
`/` filter · `c` clear · `r` reconnect · `E` export to `./dcompose-<name>-<time>.log`

**Images**: `n` pull new · `p` re-pull · `d`/`D` remove / force remove · `P` prune dangling ·
`A` prune all unused · `i` inspect

**Volumes**: `d` remove · `P` prune anonymous · `A` prune all unused · `i` inspect

**Networks**: `d` remove · `P` prune unused · `i` inspect

**Disk**: `↑↓` select a row · `P` prune it (dangling images, stopped containers, anonymous
volumes, dangling build cache) · `A` prune all unused images, volumes or build cache · `R` recalculate

Every destructive action asks for confirmation first.
