# Packager

A small Bash package manager on top of pacman, built for Frost Linux. There it
replaces the `pacman` command, whose program is in `/usr/lib/packager`. Use short commands
for everyday tasks or pass pacman flags directly. Pacman handles dependency
resolution, package signatures and transactions using the system configuration.

## Install

You need Bash, pacman, make and GNU coreutils. Frost Linux already ships a
copy. To install this standalone version under `/usr/local/bin`, run

```sh
git clone https://github.com/Project-Frost/packager.git
cd packager
make test
sudo make install
```

Use `make install DESTDIR="$PWD/stage" PREFIX=/usr` to stage a package.
To remove a manual default installation, remove only `/usr/local/bin/packager`.

## Commands

| Example | Pacman arguments |
| --- | --- |
| `packager search ripgrep` | `-Ss ripgrep` |
| `sudo packager install ripgrep` | `-S --needed ripgrep` |
| `packager -Qi ripgrep` | `-Qi ripgrep` |
| `sudo packager install steam` | `-Syu --needed steam` and its Vulkan drivers |
| `sudo packager remove ripgrep` | `-R ripgrep` |
| `sudo packager upgrade` | `-Syu` |
| `sudo packager clean` | `-Sc` |
| `sudo packager refresh` | `-Sy` |

Prefer `upgrade` for routine updates. Refreshing only the databases and then
installing individual packages can lead to a partial upgrade. Run a full
upgrade before installing packages after a refresh.

Packager adds `--color auto` and forwards the remaining arguments and exit
status. Run `packager --help` for usage. On Frost Linux only, the first
privileged short-form sync or local install initializes the Arch and Artix
keyrings if the Frost readiness marker is absent. Other systems must already
have a working pacman configuration. No repository configuration is installed.

### Steam

`sudo packager install steam` also upgrades the system, so that the 32-bit
libraries match the 64-bit ones, and adds the Vulkan drivers for your graphics
card. It needs a repository with 32-bit packages: `lib32` on Artix, `multilib`
on Arch. Frost Linux has `lib32` enabled.

## Tests

Run `make test` as a regular user. The tests replace pacman and pacman-key
with local stubs and check alias expansion, argument boundaries, help and
exit status without modifying the package database.
