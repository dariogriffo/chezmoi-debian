<div align="center">

# chezmoi

**Manage your dotfiles across multiple diverse machines, securely.**

![GitHub Release](https://img.shields.io/github/v/release/twpayne/chezmoi?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/twpayne/chezmoi)

</div>

## About

chezmoi keeps your personal configuration files (dotfiles) in a git
repository and applies them to every machine you use. Templates handle the
small differences between machines, secrets can come from your password
manager or be encrypted with age or gpg, and scripts handle everything else.

Get started with your existing dotfiles repository:

```sh
chezmoi init --apply <your-github-username>
```

or start a new one with `chezmoi init`, then `chezmoi add ~/.bashrc`,
`chezmoi edit ~/.bashrc` and `chezmoi apply`.

Shell completions for bash, zsh and fish are installed.

**Updates come through apt.** `chezmoi upgrade` would download upstream's
`.deb` and install it with dpkg, bypassing apt; use `sudo apt upgrade`
instead.

**[Read the documentation](https://www.chezmoi.io/)**
