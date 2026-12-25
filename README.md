# eli

<a href="https://github.com/orgs/limadelic/projects/1?filterQuery=label%3A%22%F0%9F%8D%8B+eli%22"><img align="left" alt="board" src="https://img.shields.io/badge/board-eli-blue?logo=github"></a>

<!-- badges-start -->

[![cukes](https://img.shields.io/endpoint?url=https%3A%2F%2Flimadelic.github.io%2Feli%2Fmain%2Fcukes%2Fbadge.json&cacheSeconds=60&v=50633351842)](https://limadelic.github.io/eli/main/cukes/report.html)

<!-- badges-end -->

eli lints the Markdown that steers Claude Code: your global `~/.claude/CLAUDE.md` and a session's `CLAUDE.local.md`. It also checks the branches of a repo. Rules files grow a line each time the agent annoys you, and eli keeps them short and straight, so the agent reads every line. It counts and measures, and never edits a file.

```sh
gem install elint
eli global    # no output means clean
```

See it in use in [The Dude's Guide to Extreme Vibe Coding](https://xvcd.org/), Chapter 3.

## Install

Ruby 3.3 or later. The gem installs the command `eli`.

`eli help` prints `usage: eli global | pr | local | rules`.

## eli global

Checks the global `~/.claude/CLAUDE.md`.

- lines: 200 at most.
- bullets: mark `-`, 7 top-level bullets per region at most, 255 characters at most.
- links: the target of a relative link must exist.
- headings: any heading is a region.

Sample output, for a file with a bullet mark `*` and a missing link:

```text
~/.claude/CLAUDE.md:5 Git mark * is not -
~/.claude/CLAUDE.md:6 Git link moon.md is not there
```

Be strict with regions: a `global` key in `~/.claude/.eli.yml` sets the regions and the limits. Without it, any heading is a region and no region is required. See Templates.

## eli pr

Checks the git repo of the current folder. Run it on the `wip` branch. eli pr expects one flow: work on `wip`, merge into `main`.

- branch: `wip`. A detached HEAD is a finding.
- branches: each is `main`, `wip`, `done`, or a name in `branches` of `.eli.yml`.
- size: `wip` has 100 files and 5000 added lines at most against `origin/main`, else `main`, unless there is a `done`. `done` has 100 files and 5000 added lines at most, and is a finding unless it has more than 50 files or more than 2000 added lines.
- repo: a `main` branch and a work tree are needed.

Sample output, for a repo with a branch `moon` and a `wip` of 101 files:

```text
pr/branches moon is not main, wip or done
pr/size wip has 101 files and no done
```

Add names to `branches` in `.eli.yml`, in the folder, a parent folder or `~/.claude/skills`. A name from `branches` is not sized:

```yaml
branches: [mars, moon]
```

## eli local

Checks the session local `CLAUDE.local.md` of the current folder, or the files and folders you name. The forms are `eli local`, `eli local FILE...`, `eli local fork NAME`, `eli local role FILE...` and `eli local gig FILE...`. A folder is walked for its lintable files: `SKILL.md`, `agents/*.md`, `CLAUDE.md` and `CLAUDE.local*.md`.

- keys: each ruling is `- <key>: <words>`, and a key has 3 words at most.
- todo: the `## Todo` section has 10 rows at most, and 200 characters at most per row. The mark is `-`.
- rules: the `## Rules` section has 50 rows at most, and 200 characters at most per row. The mark is `-`.
- swears: a row has no swear word of the list.
- dates: a row has no date.

Sample output, for a file `sol/CLAUDE.local.md` with a ruling that has no colon under `## Rules`:

```text
sol/CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
```

## eli CLAUDE.md

`eli CLAUDE.md` runs in ruby. It checks a `CLAUDE.md` for size 200, bullets with mark `-`, and links that exist. A `.eli.yml` in the folder, a parent or `~/.claude/skills` is checked for its keys only: an unknown key is named and exit 2, a bad value stops the lint, exit 2. A config with `patterns:` runs in the npm eli.

## eli rules

Prints the rule texts of a list, one line each: `eli rules core`, `eli rules fork` or `eli rules local`. `eli rules` with no name prints nothing. An unknown name is an error, exit 2. The bullet mark is checked by `eli local` too, but is not in the texts.

## Exit codes

All commands use the same codes:

- `0`: clean, no output. `eli local` with no file, or `eli local fork NAME`, prints `<file> is clean`
- `1`: a finding, one line for each
- `2`: an error on stderr, e.g. `no ~/.claude/CLAUDE.md` or `.eli.yml branches: invalid value 5`

## Templates

`eli global`, `eli pr` and `eli local` read a yaml template from the gem: `global.yml`, `pr.yml` and `local.yml`. The global shape, with generic names:

```yaml
file: ~/.claude/CLAUDE.md
lines: 200
bullets:
  mark: "-"
  max: 7
  chars: 255
links: exist
```

- `file`: the file to check. `~/` is your home folder.
- `lines`, `bullets` and `links`: the limits. `links: exist` checks the relative links.

The templates are in the gem; you cannot give your own. To be strict, add a `global` key to `~/.claude/.eli.yml`. It has the same keys as the template, except `file`, and goes on top of it. Only the keys you set change:

```yaml
global:
  bullets:
    max: 9
  regions:
    Moon: { required: true }
    Sol: { bullets: { max: 20 } }
```

- `regions`: when set, each heading must be a region of it, and `required: true` makes a region required. A region can set its own limit, which overrides the file's.

## More

Other checks, such as `eli skill`, come with the npm eli on the PATH: https://github.com/limadelic/eli/blob/main/NPM.md. `eli agent`, a folder or file that is not a CLAUDE.md or a local, and a `.eli.yml` with `patterns:` need it too.
