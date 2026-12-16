Dotfiles 2

Using GNU stow to manage dot files from a repo cross platform Linux and Mac.

- New branch in dotfiles (currently managed by chezmoi)
- bin/
- bin/dot -- Helper script

Each app is a topic directory in the root of the repo.
Each topic

- topic/path.sh -- sourced on /.profile
- topic/*.zsh -- loaded into zshrc
- topic/*.bash -- loaded into bashrc
- topic/install.sh -- ran on install
- topic/config/ -- symlinked to $XDG_CONFIG_HOME.
- topic/home

How about platform-specific stuff?
install-darwin.sh
install-linux.sh

## Thoughts

- Put system into /dot/
- Check: Clashing file names

- To install, symlink
- Testing something Good
- That there
- There Is is something

- Good test
