![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/chezmoi-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/chezmoi-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/chezmoi-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/chezmoi-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/chezmoi-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>chezmoi for Debian
   </p>
</h1>
<p align="center">
 Manage your dotfiles across multiple diverse machines, securely.
</p>

# chezmoi for Debian

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [chezmoi](https://github.com/twpayne/chezmoi/) hosted at
[deb.griffo.io](https://deb.griffo.io)

**The package and the command are both `chezmoi`**, the same name as the
package in Debian's archive (forky and sid; bookworm, trixie and Ubuntu don't
ship it). This package carries the latest upstream release, so on forky it
replaces the archive's older `chezmoi` on a normal `apt upgrade`. It keeps
the archive package's layout (`/usr/bin/chezmoi`, bash completion in
`/usr/share/bash-completion/completions/chezmoi`) and adds upstream's zsh and
fish completions.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures (every Linux build upstream publishes that the mirror
carries; upstream's mips64/mips64le builds have no suite here):
- amd64 (x86_64), arm64 (aarch64), armhf (32-bit ARM, hard float)
- armel (32-bit ARM, soft float), i386 (32-bit x86)
- ppc64el, s390x, riscv64, loong64

All of them run on every suite: amd64 is upstream's glibc build (glibc 2.34,
older than any supported suite's) and every other architecture is a static
binary with no dependencies. Which architectures each suite actually carries
is up to the distribution (e.g. Ubuntu has no armel, loong64 or i386 packages
on the mirror).

One package per architecture is built and shared by every suite
(`chezmoi_<version>-<build>~griffo_<arch>.deb`). It repackages upstream's own
`.deb`: the binary and the bash, zsh and fish completions are shipped
unchanged, with our own control data (dependencies measured per architecture,
`Recommends: git` as in Debian's package).

### `chezmoi upgrade`

Upstream's binary keeps its self-update command (Debian's own build compiles
it out). On a package install, `chezmoi upgrade` downloads upstream's `.deb`
from GitHub and installs it with `dpkg -i`, bypassing apt. Don't use it:
updates come through apt (`sudo apt update && sudo apt upgrade`). If it has
been run, nothing breaks: our next release (`<version>-1~griffo`) sorts above
upstream's bare `<version>`, so apt takes over again.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the chezmoi source code, see
[chezmoi](https://github.com/twpayne/chezmoi/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-chezmoi-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-chezmoi-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/chezmoi-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y chezmoi
```

Then start from your dotfiles repository:

```sh
chezmoi init --apply <your-github-username>
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/chezmoi-debian/releases) page.
2. Install it with apt, so the dependencies are pulled in.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <chezmoi_version> <build_version> <architecture>
# Example: ./build.sh 2.75.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <chezmoi_version> <build_version> all
# Example: ./build.sh 2.75.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armel, armhf, i386, loong64, ppc64el, riscv64, s390x)

## Disclaimer

- This repo is not open for issues related to chezmoi. This repo is only for _unofficial_ Debian packaging.
