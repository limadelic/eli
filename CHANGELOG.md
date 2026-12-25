# Changelog

## 0.0.2

- `eli local` runs in ruby: `eli local`, `eli local FILE...`, `eli local fork NAME`, `eli local role FILE...` and `eli local gig FILE...`.
- `eli global` takes any section by default. 0.0.1 required the Core rules and refused other names.
- A `global:` key in `~/.claude/.eli.yml` sets the regions and the limits of `eli global`.
- A region can have a number for a name.
- A broken or unreadable `.eli.yml` is a clean error, exit 2.
- A folder named `.eli.yml` is no config.

## 0.0.1

- `eli pr` checks the branches and the size of `wip` and `done`.
- `eli global` checks `~/.claude/CLAUDE.md` for lines, bullets and links.
