# eli

<!-- badges-start -->

[![cukes](https://img.shields.io/endpoint?url=https%3A%2F%2Flimadelic.github.io%2Feli%2Fmain%2Fcukes%2Fbadge.json&cacheSeconds=60&v=50633351842)](https://limadelic.github.io/eli/main/cukes/report.html)

<!-- badges-end -->

The md linter for Claude skills and elita agents.

## Words

```
eli [paths]                  lint files and folders
eli skill <paths>            lint skills
eli local [paths]            lint locals; with no path, the local of this folder
eli local fork <name>        lint CLAUDE.local.<name>.md
eli rules core|fork|local    print the rules of a kind
eli pr                       check the wip, main and done branches (gem only)
eli global                   check the global ~/.claude/CLAUDE.md
eli <pattern> <folder>...    check folders against a pattern
```

eli takes no flags. A path that starts with `-` is given with `./`, as `./-x.md`. `fork` is a word only right after `local`. Any other first word is a path, or a pattern name.

## Config

eli lints the files you pass. A dir is searched recursively. `SKILL.md` is a skill. A `.md` file directly in an `agents` dir is an agent, for example `.claude/agents/x.md`. `eli <folder>` also reads each `CLAUDE.md`, with only the link check, the bullet marker `-` and a size limit of 200 lines. Other `.md` files are skipped.

Config is a `.eli.yml` file with these keys:

```yaml
sections: 7
steps: 7
step: 255
bullet: "-"
```

| Key        | Counts                                                         | Default |
| ---------- | -------------------------------------------------------------- | ------- |
| `sections` | `##` sections in a file                                        | 7       |
| `steps`    | top-level items in a section, bullets and paragraphs alike     | 7       |
| `step`     | characters in one top-level item, a link counts its label only | 255     |
| `bullet`   | the list marker, `-`, `*` or `+`                               | `"-"`   |
| `branches` | extra branch names that `eli pr` accepts, a list of texts      | none    |

Each numeric key takes a number N. A count over N is a finding at N. `bullet` takes one marker, `"-"`, `"*"` or `"+"`, and a bullet with another marker is a finding. Any other value is invalid.

Lookup: the first value set wins per key. The order is each `.eli.yml` from the current dir up to the root, nearest first, then `~/.claude/skills/.eli.yml`, then the defaults.

Output is `<path>:<line> <id> <actual> > <max>`:

```
wide/SKILL.md:21 sections 8 > 7
wide/SKILL.md:13 steps 8 > 7
```

Frontmatter is checked on every skill and agent. `name` is required, max 64 characters in a skill and 256 in an agent. In a `SKILL.md`, `name` is the name of its folder and uses only `a-z`, `0-9` and `-`. In an agent, `name` has no colon and does not start with a dash. `description` is required, max 1024 characters. A missing field is a finding, as `<path>:1 name missing`. Frontmatter that does not parse is a finding, as `<path>:1 frontmatter does not parse`. Config cannot set or turn these off.

Each name in an agent's `skills` must have a `SKILL.md` in `.claude/skills/<name>` of the agent's folder or of a folder above it, or in `~/.claude/skills`, and a missing one is a finding, as `<path>:<line> skills <name> does not exist`. A skill built into Claude Code is not known to eli, so it is reported too.

A markdown link to a file or folder that does not exist is a finding, as `<path>:<line> link <target> does not exist`. A reference definition is checked the same way, and so is a link in a footnote definition. A target that ends in `/` must be a folder. A web link, a `#heading`, a `mailto:` link and an image are not checked.

Exit codes:

- `0`: clean
- `1`: a finding
- `2`: an unknown key (for example `width` or `skill`) or an invalid value (for example `[warn, 2]`). With an invalid value, eli checks no files.

## Local

- `eli local <paths>` and `eli skill <paths>` check each file with its kind of rules.
- With `local`, `CLAUDE.local.<x>.md` gets the fork rules and any other file gets the core rules. `eli skill` gives every file the skill rules.
- Output is `<file>:<line> <rule> <message>`, sorted by file, then line.
- Exit codes: `0` clean, `1` a finding, `2` no file.
- `eli local` checks the local of this folder. Each finding starts with the full path of the file, and a clean file gives `<full path> is clean`. With no local there, it gives `no file <full path>`.
- `eli local fork <name>` checks `CLAUDE.local.<name>.md` the same way.
- Lines inside code fences are skipped.
- `eli rules core|fork|local` prints the rules of that kind as plain lines.

Rules:

- `local/keyed`: a `- ` line that is not `- <key>: <words>`.
- `local/nodate`: a `- ` line with a date, such as `2026-12-08`, `Dec 8` or `8 Dec`.
- `local/nohuman`: a `- ` line that names the human, in any case.
- `local/swear`: a `- ` line with a swear word.
- `local/dupkey`: a key that repeats an earlier key in its section. The hit is the repeat.
- `local/keylen`: a key of more than 3 words. The hit is the ruling line.
- `local/linelen`: a `## Todo` or `## Rules` row of more than 200 characters. The hit is the row.
- `local/cap`: a `## Todo` section with more than 10 `- ` rows, or a `## Rules` section with more than 50. The hit is the first row over the limit.
- `local/shape`: a heading that is not a section of its kind, a section out of order, or a `- ` row under no section. The hit is the heading or the first such row. A core (`CLAUDE.local.md`) may start with `## Locals`, which must be its first section, then `## Riley`, `## Todo` and `## Rules`, in that order. A fork (`CLAUDE.local.<x>.md`) has no `## Locals`. It starts with `## Riley`, then `## Todo` and `## Rules`, in that order. Each section is used one time: a second heading of a known section is a hit, `"## Riley" is already at line <n>`. A H1 first heading is a title.
- `local/index`: a row under `## Locals` that is not `- <fork name>: <abs path>`.

## Patterns

`eli <name> <folder>...` checks each folder against the files of a pattern, for a pattern name that is not `local`, `rules` or `skill`. For `solo` and `idol`, `{name}` is the basename of the folder, so `eli solo moon` checks the folder `moon` as the solo `moon`. For `fork`, `{name}` is each row name under `## Locals`.

The built-in patterns:

```yaml
idol:
  claude: CLAUDE.md
  agent: ~/dude/silos/{name}/.claude/agents/{name}.md
fork:
  local: CLAUDE.local.{name}.md
solo:
  claude: CLAUDE.md
  skill: .claude/skills/{name}/SKILL.md
  agent: .claude/agents/{name}.md
```

A `patterns:` key in a `.eli.yml` adds a pattern, or replaces the pattern of the same name as a whole. The nearest config wins, in the same order as the config lookup:

```yaml
patterns:
  duo:
    claude: NOTES.md
```

A fork `local` path must have `{name}` exactly one time. This is checked when the config loads:

```
.eli.yml patterns: fork.local must have {name} one time
```

A path that starts with `~/` expands to your home dir, in a pattern path only. A folder argument never expands.

A fork is a row `- <name>: <path>` under `## Locals` in `<folder>/CLAUDE.local.md`. The path must be absolute. `~/` is not expanded in a row.

Output kinds, one sample each. The samples run in `/work`:

```
moon solo/skill has no file .claude/skills/moon/SKILL.md
moon fork/local nova is /moon/nova.md, not /work/moon/CLAUDE.local.nova.md
moon fork/local CLAUDE.local.sol.md has no row
moon cannot be read
```

- `has no file`: a pattern path that is missing.
- `is <path>, not <expected>`: a fork row that does not point to its fork local.
- `has no row`: a fork local with no row under `## Locals`.
- `cannot be read`: a folder that cannot be listed.

Exit codes: `1` a finding, `2` a config error or a folder that cannot be read.

## PR

`eli pr` is in the gem `elint`, not the npm package. It runs on `wip`, with only `main`, `wip` and `done` as branches.

- A `wip` is at most 100 files and 5000 lines against main. Over the max with no `done` is a finding.
- A `done` is at most 100 files and 5000 lines against main. `origin/done` is sized when it exists.
- A `done` has more than 50 files or more than 2000 lines, unless it has no difference from main.
- `branches` in `.eli.yml` adds names that the gem's `eli pr` accepts, for example `branches: [mars, moon]`. A name from `branches` is not sized.

## JS projects

For a new JS project, use the shared lint config.

Install the dev dependencies:

```sh
npm install -D eslint @stylistic/eslint-plugin prettier jscpd github:limadelic/eli
```

Add these keys to `package.json`:

```json
{
  "type": "module",
  "scripts": {
    "lint": "prettier --check . && eslint . && jscpd --threshold 0 --min-lines 3 --min-tokens 20 --format javascript --reporters console --ignore \"**/node_modules/**\" ."
  }
}
```

Then make `eslint.config.js` one line:

```js
export { default } from "@elita/eli/eslint";
```

The shared config enforces:

- functions of 5 lines or fewer, files of 100 lines or fewer, lines of 80 characters or fewer
- complexity 1: no `if`, ternary, `&&`, `||` or `??`
- nesting depth 2, at most 5 parameters, one-word lowercase names
- no comments, no inline eslint config
- no negated conditions, debugger, unused expressions or unused vars, self-compare, constant conditions
- `local/noalias`: a rename is reported, except an import whose name is not one lowercase word
- `local/noqualified`: a call through a namespace import, or a default or `default as` import of a built-in, with or without `node:`, such as `fs.readFileSync()`
