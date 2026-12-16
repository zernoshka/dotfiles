# dotfiles

Almost all configuration that a package needs should be contained within the directory.

- `install.sh`: if present, runs after install
- `env.sh`: if present, runs on ~/.profile
- `login.sh`: if present, runs once on login shell
- `home/*`: if present, is symlinked to `$HOME/*`
- `config/*`: if present, is symlinked to `$XDG_CONFIG_HOME/{topic}/*`
- `bin/*`: if present, is symlinked `$HOME/.local/bin/*`

## Rules

1. Append `-darwin` or `-linux` to the above special scripts to execute on a target platform.
2. Append `.sh` to run on all shells, `.bash` to run only in bash, and `.zsh` to run only in zsh.
3. Manage `$PATH` through `shell/home/.profile`, so that it can be ordered.
4. Use `Brewfile` to install packages.
