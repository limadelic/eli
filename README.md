# eli

<!-- badges-start -->

[![cukes](https://img.shields.io/endpoint?url=https%3A%2F%2Flimadelic.github.io%2Feli%2Fmain%2Fcukes%2Fbadge.json&cacheSeconds=60&v=50633351842)](https://limadelic.github.io/eli/main/cukes/report.html)

<!-- badges-end -->

eli is an md linter. This gem has two checks: `eli global` and `eli pr`.

## Install

```sh
gem install elint
```

Ruby 3.3 or later. The gem installs the command `eli`.

## eli global

`eli global` checks the global `~/.claude/CLAUDE.md`.

- lines: the file has 200 lines at most.
- bullets: each bullet has the mark `-`, a region has 7 top-level bullets at most, and a bullet has 255 characters at most. One region has 20.
- links: a relative link is a file that exists. A web link, a `mailto:` link, a link that starts with `/` or `~`, and a `#heading` are not checked.
- regions: each heading is a region of the template. A region that is required must be there.

Sample output, for a file with a bullet mark `*` and a missing link:

```text
~/.claude/CLAUDE.md:5 Git mark * is not -
~/.claude/CLAUDE.md:6 Git link moon.md is not there
```

Exit codes:

- `0`: clean, no output
- `1`: a finding, one line for each
- `2`: no `~/.claude/CLAUDE.md`, as `no ~/.claude/CLAUDE.md`

## eli pr

`eli pr` checks the git repo of the current folder. Run it on the `wip` branch. It checks:

- branch: the current branch is `wip`. A detached HEAD is a finding.
- branches: each branch is `main`, `wip`, `done`, or a name in `branches` of `.eli.yml`.
- size: `wip` has 100 files and 5000 added lines at most against `main`, unless there is a `done`. `done` has 100 files and 5000 added lines at most, and is a finding unless it has more than 50 files or more than 2000 added lines, or no difference from `main`.
- base: `origin/main` is the base when it exists, else `main`. `origin/done` is sized when it exists.
- a repo needs a `main` branch and a work tree, else `pr/main is missing` or `pr/repo is not a git repo`.

Sample output, for a repo with a branch `moon` and a `wip` of 101 files:

```text
pr/branches moon is not main, wip or done
pr/size wip has 101 files and no done
```

Exit codes:

- `0`: clean, no output
- `1`: a finding, one line for each
- `2`: an invalid `branches` value, as `.eli.yml branches: invalid value 5`

`branches` in `.eli.yml` adds names that `eli pr` accepts. A name from `branches` is not sized. eli reads the first `.eli.yml` from the current folder up that has `branches`, then the `.eli.yml` in the skills folder of your home.

```yaml
branches: [mars, moon]
```

## Templates

`eli global` and `eli pr` read a yaml template from the gem: `global.yml` and `pr.yml`. A template declares the file, the limits and the regions. The shape, with generic names:

```yaml
file: ~/.claude/CLAUDE.md
lines: 200
bullets:
  mark: "-"
  max: 7
  chars: 255
links: exist
regions:
  Moon: { required: true }
  Sol: { bullets: { max: 20 } }
```

- `file`: the file to check. `~/` is your home folder.
- `lines`, `bullets` and `links`: the limits. A value of `exist` for `links` checks the relative links.
- `regions`: each heading that the check knows. `required: true` makes a heading required. A region can set a limit for itself, which overrides the limit of the file for that region.

The limits of `global` are `lines: 200`, `bullets` with `mark: "-"`, `max: 7` and `chars: 255`, `links: exist`, and one region with `bullets: { max: 20 }`. The limits of `pr` are `branches: [main, wip, done]`, and `done` with `min: { files: 50, lines: 2000 }` and `max: { files: 100, lines: 5000 }`.

You cannot give a template of your own. The gem has only these two templates, and `eli <name>` finds only those.

The other commands, `eli <paths>`, `eli skill`, `eli local`, `eli rules` and `eli <pattern>`, are in the npm eli: https://github.com/limadelic/eli/blob/main/NPM.md
