# Dotfiles 4

## Primitives

1. link
2. copy
3. concat
4. run

## dot cli

```
dot                   # Apply
dot s status [topic]  # Inspect
dot a apply --dry-run # Preview
dot i install         # Install dependencies
dot x remove nvim     # Remove a topic
dot e edit [optional/path/to/file]          -> open $ROOT/optional/path/to/file in $EDITOR
dot r run (script)
dot new <topic> [OPTIONS]
  -c --config name
  -b --brew 'brew "git"'
  --zlogin
  --bash
  --install
  --
```

## dot.toml

Allows configuraton of:

1. What files link to where
2. Which files are copied and where
3. Which file are concatenated
4. What is run
