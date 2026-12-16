# Dotfiles

A simple, topic-based dotfiles manager.

Each topic is self-contained: configuration, shell integration, binaries, and installation scripts live together.

## Structure

```text
.
├── _bootstrap/     # Machine setup scripts
├── _dot/           # Dotfiles manager
├── shell/
│   ├── home/       # Files linked into $HOME
│   ├── env.sh      # Shared shell environment
│   ├── env.bash    # Bash-specific environment
│   └── login.sh    # Login shell configuration
├── git/
│   ├── config/     # Linked into $XDG_CONFIG_HOME/git
│   ├── home/       # Linked into $HOME
│   └── install.sh  # Installation script
├── nvim/
│   └── config/
└── Brewfile
```

Directories beginning with `_` are reserved for infrastructure and are not treated as topics.

## Conventions

Each topic can contain:

| Path                | Behaviour                                 |
| ------------------- | ----------------------------------------- |
| `install.sh`        | Runs after package installation           |
| `install-darwin.sh` | macOS-specific installation               |
| `install-linux.sh`  | Linux-specific installation               |
| `env.sh`            | Shared shell environment                  |
| `env-darwin.sh`     | macOS-specific environment                |
| `env.bash`          | Bash-specific environment                 |
| `env.zsh`           | Zsh-specific environment                  |
| `login.sh`          | Shared login shell configuration          |
| `home/*`            | Symlinked into `$HOME`                    |
| `config/*`          | Symlinked into `$XDG_CONFIG_HOME/{topic}` |
| `bin/*`             | Symlinked into `$HOME/.local/bin`         |

Shell scripts can use `.bash` or `.zsh` suffixes to target individual shells. Platform-specific variants use `-darwin` or `-linux`.

Shared shell scripts are compiled together with their platform and shell-specific counterparts into `$XDG_STATE_HOME/dot/`.

Manage `$PATH` through `shell/home/.profile` to control ordering.

## Installation

Run the bootstrap scripts in `_bootstrap/` to prepare a new machine, then apply the dotfiles.

Use `Brewfile` to manage Homebrew dependencies. Topic-specific installation scripts run after package installation.

## Usage

```bash
# Apply everything
./_dot/dot.sh

# Preview changes
./_dot/dot.sh apply --dry-run --debug

# Install packages
./_dot/dot.sh install

# Inspect current state
./_dot/dot.sh status

# Remove a topic's links
./_dot/dot.sh remove nvim

# Replace conflicting files
./_dot/dot.sh apply --force

# Skip conflicting files
./_dot/dot.sh apply --skip

# Use another repository
./_dot/dot.sh --root ~/src/dotfiles apply
```

Requires Bash 4 or newer.
