# eli

<a href="https://github.com/orgs/limadelic/projects/1?filterQuery=label%3A%22%F0%9F%8D%8B+eli%22"><img align="left" alt="board" src="https://img.shields.io/badge/board-eli-blue?logo=github"></a>

<!-- badges-start -->

[![cukes](https://limadelic.github.io/eli/main/cukes/badge.svg?v=52827692125)](https://limadelic.github.io/eli/main/cukes/report.html)
[![specs](https://limadelic.github.io/eli/main/specs/badge.svg?v=52827692125)](https://limadelic.github.io/eli/main/specs/specs.html)
[![lint](https://limadelic.github.io/eli/main/lint/badge.svg?v=52827692125)](https://limadelic.github.io/eli/main/lint/lint.html)

<!-- badges-end -->

eli lints the Markdown that steers Claude Code: your global `~/.claude/CLAUDE.md`, a session's `CLAUDE.local.md`, skills and agents. It also checks the branches of a repo. Rules files grow a line each time the agent annoys you, and eli keeps them short and straight, so the agent reads every line. It counts and measures, and never edits a file.

```sh
gem install elint
eli global    # no output means clean
```

See it in use in [The Dude's Guide to Extreme Vibe Coding](https://xvcd.org/), Chapter 3.

## Install

Ruby 3.3 or later. The gem installs the command `eli`.

`eli help` prints `usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | solo | idol | fork | PATH...`.

## eli global

Checks the global `~/.claude/CLAUDE.md`.

- lines: 200 at most.
- bullets: mark `-`, 7 top-level bullets per region at most, 20 in `Shortcuts`, 255 characters at most. The count is the text after `- `; the mark is not counted.
- links: the target of a relative link must exist.
- headings: any heading is a region. A region with its own `bullets` is a list: a block in it that is not an item is a fault.

Sample output, for a file with a bullet mark `*` and a missing link:

```text
~/.claude/CLAUDE.md:3 Mars mark * is not -
~/.claude/CLAUDE.md:4 Mars link moon.md is not there
```

Be strict with regions: a `global` key in `~/.claude/.eli.yml` sets the regions and the limits. Without it, any heading is a region and no region is required. See Templates.

`eli global spec` prints the template of the global, mixed with `~/.claude/.eli.yml`, as block yaml. It writes nothing.

```text
file: "~/.claude/CLAUDE.md"
lines: 200
bullets:
  mark: "-"
  max: 7
  chars: 255
links: exist
regions:
  Shortcuts:
    bullets:
      max: 20
open: true
```

## eli pr

Checks the git repo of the current folder. Run it on the `wip` branch. It expects one flow: work on `wip`, merge into `main`.

- branch: `wip`. A detached HEAD is a finding.
- shallow: a shallow clone with no `main` or no merge base gives `pr/repo is shallow, run git fetch --unshallow origin '+refs/heads/*:refs/remotes/origin/*'`, exit 1.
- branches: each is `main`, `wip`, `done`, or a name in `branches` of `.eli.yml`.
- size: `wip` has 100 files and 5000 added lines at most against `origin/main`, else `main`, unless there is a `done` with a difference from `main`; an empty or merged `done`, squash merges too until `main` changes the same lines, counts as no `done`; delete `done` after the merge. `done` has 100 files and 5000 added lines at most, and is a finding unless it has more than 50 files or more than 2000 added lines.
- repo: a `main` branch and a work tree are needed.
- move: a file added in `wip` that is a move of a deleted file, at 50% or more similar, but not paired by git at 50%, is a finding. Its line gives the old path and says to put the `git mv` and the edit in different PRs.

Sample output, for a repo with a `wip` of 101 files and no `done`:

```text
pr/size wip has 101 files and no done
```

Add names to `branches` in `.eli.yml`, in the folder, a parent folder or `~/.claude/skills`. `eli pr` allows a name in `branches`, so it gives no `pr/branches` line for it. Only `wip` and `done` are sized.

```yaml
branches: [mars, moon]
```

## eli local

Checks the session local `CLAUDE.local.md` of the current folder, or the files and folders you name. The forms are `eli local`, `eli local FILE...`, `eli local fork NAME`, `eli local role`, `eli local role FILE...`, `eli local gig` and `eli local gig FILE...`. A folder is walked for its locals: `CLAUDE.local.md` and `CLAUDE.local.NAME.md`. The walk does not go into `.git`, `.trash` and `node_modules`.

- keys: each ruling is `- <key>: <words>`, and a key has 3 words at most. A nested row under `## Todo`, `## Rules` or a fork's `## Plans` gives `local/keyed`.
- lists: a section with bullets (`## Todo`, `## Plans`, `## Cards`, `## Rules`) has only items. Plain text, a table, a code block, a quote or a comment there gives `local/list`.
- todo: the `## Todo` section has 10 rows at most, and 200 characters at most per row. The mark is `-`.
- plans and cards: `## Plans` and `## Cards` are optional, after `## Todo` in a core local, in that order. Each has 10 rows at most, and 200 characters at most per row. The mark is `-`. A fork's plan file is in `plans/<fork>/` beside the local, or in `~/.claude/plans/`.
- rules: the `## Rules` section has 50 rows at most, and 200 characters at most per row. The mark is `-`.
- swears: a row has no swear word of the list.
- dates: a row has no date.
- chars: a row is counted from the text after `- `; the mark is not counted.
- role: `eli local role` adds `needs a role line`: the file needs a `- role: <words>` row. In the other forms, a role row is a finding.
- gig: `eli local gig` adds `needs a gig line` to a core local: it needs a `- gig: <words>` row, unless it is only its heading. A gig row is a finding in a fork.
- fork: `## Riley` is required and the first section. `## Plans`, `## Cards`, `## Todo` and `## Rules` are optional, in that order. `## Plans` comes right after `## Riley`.

Sample output, for a file `sol/CLAUDE.local.md` with a ruling that has no colon under `## Rules`:

```text
sol/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>"
```

## eli PATH

`eli PATH...` checks each file or folder you name. A file is checked by its name: `SKILL.md` is a skill, `agents/*.md` is an agent, `CLAUDE.md` is a Claude file and `CLAUDE.local*.md` is a session local. A folder is walked for these files.

- skill: `name` and `description` in the frontmatter, not empty. `name` is the folder name, with only a-z, 0-9 and dash. `name` has 64 characters at most, `description` 1024.
- skill body: 7 `##` sections at most, 7 steps at most in a section, 255 characters at most in a step. A step is a block under a `##` heading, such as a list item. A table counts its cells as step text, header too, with one space between cells. A bullet mark is `-`. A relative link must exist. A link may start with `${CLAUDE_SKILL_DIR}` (the folder of the SKILL.md) or `${CLAUDE_PLUGIN_ROOT}` (the folder with `.claude-plugin`), and eli looks there.
- agent: `name` and `description` in the frontmatter, not empty. `name` has no colon and does not start with a dash, and has 256 characters at most. The body rules are the same as for a skill. In `.claude/agents/`, each skill in `skills` must exist as `.claude/skills/NAME/SKILL.md` in the project, in a folder above it, or in `~/.claude/skills`.
- CLAUDE.md: 200 lines at most, bullet mark `-`, and relative links that exist.

Sample output, for a folder with a skill that has a bullet mark `*` and a `CLAUDE.md` with a missing link:

```sh
eli .
```

```text
moon/SKILL.md:8 bullet * must be -
sol/CLAUDE.md:3 link mars.md does not exist
```

A file with no rules is skipped among others. Alone, it gives the line `eli does not run "mars.md"`:

```sh
eli mars.md
```

```text
eli does not run "mars.md"
```

## Patterns

`eli WORD FOLDER...` checks each folder for the files of a word. A missing file is one line. The words are:

| Word | Files of the folder |
|------|---------------------|
| `solo` | `CLAUDE.md`, `.claude/skills/{name}/SKILL.md`, `.claude/agents/{name}.md` |
| `idol` | `CLAUDE.md`, `.claude/agents/{name}.md` |
| `fork` | `CLAUDE.local.{name}.md`, one for each name in the `## Locals` rows of `CLAUDE.local.md`. Each row is `- <fork name>: <absolute path to the .md>`; a markdown table row is not read. |

`{name}` is the name of the folder. Example:

```sh
eli solo moon
```

```text
moon solo/agent has no file .claude/agents/moon.md
```

Your own word goes in `patterns` of `.eli.yml`, in the folder, a folder above it or `~/.claude/skills`. The nearest file with the word wins. eli knows four files: `agent`, `claude`, `local` and `skill`, and the path of each is relative to the folder. `{name}` is the folder name, and `local` needs `{name}` one time. A path that starts with `~/` is in your home folder. The command words `cukes`, `global`, `help`, `langs`, `local`, `pr`, `rules` and `skill` cannot be a word. Example:

```yaml
patterns:
  sol:
    agent: .claude/agents/{name}.md
```

```sh
eli sol moon
```

```text
moon sol/agent has no file .claude/agents/moon.md
```

## .eli.yml

eli reads the `.eli.yml` of the folder where it runs, and those of the folders above it, and `~/.claude/skills`; not the one in the folder of a file that you name. `eli global` also reads `~/.claude/.eli.yml` for its `global` key, and names an unknown key in it. The nearest value of a key wins: the nearest file with the key counts, and the lists are not joined. A key that is not listed here is named as an unknown key, and exit 2.

- `sections`: `##` sections of a skill or agent. Default 7.
- `steps`: steps in a section. Default 7.
- `step`: characters in a step. Default 255.
- `bullet`: the mark of a step, `-`, `*` or `+`, in quotes, like `"*"`. Unquoted `*` does not parse. Default `-`.
- `branches`: the names that `eli pr` allows, as a list. No default.
- `patterns`: your own words, see Patterns.
- `global`: the limits of `eli global`, see Templates.
- `local`: a limit of `CLAUDE.local.md` for one section, `chars` or `max`, at most the shipped limit. No default.

## eli rules

Prints the rule texts of a list, one line each: `eli rules core`, `eli rules fork` or `eli rules local`. `eli rules` with no name is an error, exit 2: `give a rules list, core, fork or local`. An unknown name is an error, exit 2. The bullet mark is checked by `eli local` too, but is not in the texts.

## eli cukes

Checks the `.feature` files that a person reads. It finds raw JSON, program code, a scenario that runs a command and shows no output, an empty line at the start or the end of an output, a line over 100 characters, two scenarios with the same steps and output, and a `> ` line that no shell parses, checked with `bash -n` on each example row of an outline; the line is never run. It takes one path, a file or a folder. The default folder is `features`.

```sh
eli cukes
```

Sample output for `features/bad.feature`, a file with raw JSON in its output.

```text
features/bad.feature:7 raw JSON, write the words that the user reads
```

A clean file prints nothing. Where eli checks nothing, it says `nothing to check in PATH` on stderr. Exit 0 when clean, 1 for a finding.

Where a cuke has a `> ` line, each other step in a `.rb` file under the features folder is named as a new step, unless its pattern is a line of `dsl.txt` in that folder.

`eli dsl [PATH]` asks the human, in a terminal, `y/n` for each new step, and only `y` adds its pattern to `dsl.txt`; with no terminal it refuses and exits 1. A regex is a line of `dsl.txt` with its flags (`/x/i`), a string is in double quotes (`"x"`), and a pattern that is not plain text is named in red and never added.

Only a person answers y/n, never an agent and never a script, except on a made-up sample.

## eli langs

Checks the tracked files of a git repo, and needs one. Run it inside a git repo when it says `not a git repo`. It names each line that runs `perl` or `python` and says to write it in ruby. A comment does not count, and a command in a string does. A `.pl` or `.py` file is always named on line 1, also when a later line has a find. It takes one path, a file or a folder. A file named as the path is checked also when git does not track it. The default folder is the current one.

```sh
eli langs
```

Sample output for a tracked `run.sh` that runs python on line 2.

```text
run.sh:2 python, write it in ruby
```

A clean file prints nothing. Exit 0 when clean, 1 for a finding.

## Exit codes

All commands use the same codes:

| Code | Case | Output |
|------|------|--------|
| 0 | clean, or nothing to check | none. `eli local` and `eli local fork NAME` print the file path and `is clean` |
| 1 | a finding | one line for each |
| 1 | no word | the usage line |
| 1 | a word with no folder | `usage: solo needs a folder` |
| 1 | a folder that is missing in `solo` or `fork` | `usage: nope is not a folder` |
| 1 | a word eli does not run | `eli does not run "skill"` |
| 2 | a file that is missing | `no file moon.md, check the path` |
| 2 | no global CLAUDE.md | `no global yet, write your rules in ~/.claude/CLAUDE.md` |
| 2 | a file that cannot be read | `FILE cannot be read` and one end: `, check its permissions`, `, its link is dead` or `, it is a folder` |
| 2 | a file that is not UTF-8 | `FILE is not UTF-8, save it as UTF-8` |
| 2 | a bad value in `.eli.yml` | `.eli.yml branches: invalid value 5` |
| 2 | a `.eli.yml` that does not parse | `.eli.yml:3 does not parse, repair the yaml` |
| 2 | an unknown key in `.eli.yml` | `.eli.yml unknown key colour` |
| 2 | no name or an unknown name for `eli rules` | `give a rules list, core, fork or local`, `unknown rules list moon, use core, fork or local` |

Notes go to stderr, findings go to stdout.

Other messages:

- `eli has no flags, type eli help`, exit 1, for a word that starts with `-`.
- `usage: eli rules [core|fork|local]`, `usage: eli cukes [PATH]` and `usage: eli langs [PATH]`, exit 1, for too many words.
- `.eli.yml unknown key local.Moon.chars`, exit 2, for a `local` key with a section that is not listed.

## Templates

`eli global`, `eli pr` and `eli local` read a yaml template from the gem: `global.yml`, `pr.yml` and `local.yml`. The global shape:

```yaml
file: ~/.claude/CLAUDE.md
lines: 200
bullets:
  mark: "-"
  max: 7
  chars: 255
links: exist
open: true
regions:
  Shortcuts:
    bullets:
      max: 20
```

- `file`: the file to check. `~/` is your home folder.
- `lines`, `bullets` and `links`: the limits. `links: exist` checks the relative links.
- `open`: `true` lets any heading be a region. `regions` only sets the limits of the headings it names.
- `regions`: the headings with their own limits. `Shortcuts` has 20 bullets at most.

The templates are in the gem; you cannot give your own. To be strict, add a `global` key to `~/.claude/.eli.yml`. It has the same keys as the template, except `file`, and goes on top of it. Only the keys you set change, except `regions` and `bullets` `max`: each takes out the regions of the template (Shortcuts with its 20), and `regions` also turns off `open`:

```yaml
global:
  bullets:
    max: 9
  regions:
    Moon:
      required: true
    Sol:
      bullets:
        max: 20
```

- `regions`: when set, each heading must be a region of it, and `required: true` makes a region required. A region can set its own limit, which overrides the file's.

A `max` of `bullets` that you set applies to every region.

A `local` key in `.eli.yml` lowers a limit of `CLAUDE.local.md` for one section, for example `local: {Rules: {chars: 40}}`. The value is `chars` or `max`, and it can only be lower than or equal to the shipped limit. Layers join by section and limit: the nearest layer wins for each limit.
