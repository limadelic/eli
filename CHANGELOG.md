# Changelog

## 0.0.2

- `eli CLAUDE.md` runs in ruby, also with a `.eli.yml` in the folder, a parent or `~/.claude/skills`.
- eli is ruby only: a word it does not run gives one line and exit 1
- `eli rules` prints the local rules in ruby: `eli rules core`, `eli rules fork` and `eli rules local`. An unknown name is an error on stderr, exit 2.
- `eli local` runs in ruby: `eli local`, `eli local FILE...`, `eli local fork NAME`, `eli local role FILE...` and `eli local gig FILE...`.
- `eli global` takes any section by default. 0.0.1 required the Core rules and refused other names.
- A `global:` key in `~/.claude/.eli.yml` sets the regions and the limits of `eli global`.
- A region can have a number for a name.
- A broken or unreadable `.eli.yml` is a clean error, exit 2.
- A folder named `.eli.yml` is no config.
- `eli global` and `eli pr` read UTF-8 in any locale. 0.0.1 counted accents as bytes and crashed on an accented branch.
- `eli help` prints the usage line in ruby, exit 0.

## 0.0.1

- `eli pr` checks the branches and the size of `wip` and `done`.
- `eli global` checks `~/.claude/CLAUDE.md` for lines, bullets and links.
