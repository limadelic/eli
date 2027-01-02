# Changelog

## 0.1.5

- `eli dsl` keys a regex with its flags (`/x/i`) and a string in double quotes (`"x"`); a pattern that is not plain text is named in red and never added to `dsl.txt`
- `eli help` prints `usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | solo | idol | fork | PATH...`
- `cukes`, `dsl` and `langs` are command words: a pattern in `.eli.yml` with one of these names is a fault
- `eli cukes` names each new step in a `.rb` file of the features folder, `file:line PATTERN is a new step, type: eli dsl`, when a cuke has a `> ` step line; a pattern in `dsl.txt` is known
- `eli dsl [PATH]` asks y/n in a terminal for each new step, and only `y` adds its pattern to `dsl.txt`; with no terminal it refuses, exit 1
- `eli cukes` names an empty line at the start or at the end of a cuke output
- `eli cukes` exits 2 with one line for a `.rb` step file or a `dsl.txt` that is not UTF-8, `is not UTF-8, save it as UTF-8`, or cannot be read, `cannot be read, <cause>`
- a step in a cuke can have a tab or more than one space after its `*`

## 0.1.4

- `.eli.yml` has a `local` key that lowers a limit of `CLAUDE.local.md` for one section, for example `local: {Rules: {chars: 40}}`; the value is `chars` or `max` and can only be lower than or equal to the shipped limit
- A `local` key with an unknown section or key, or a value over the shipped limit, is named in one line
- `Locals` in a local has 10 rows or fewer, and each row has 200 characters or fewer
- `eli cukes PATH` names the cuke lines a person cannot read: raw JSON, program code, nothing shown, a line over 100 characters, and two scenarios with the same steps and output, and a `> ` line that no bash parses; it takes one path
- `eli langs` names each tracked line that runs perl or python, in a script or a heredoc; it needs a git repo
- `eli global spec` prints the template of the global, mixed with `~/.claude/.eli.yml`, as block yaml; it writes nothing
- `eli help` prints `usage: eli global [spec] | pr | local | rules | cukes | langs | solo | idol | fork | PATH...`
- `eli pr` names a moved file with its old path, not its score
- A `1.` item right under a paragraph is an item, and it ends the paragraph
- `cukes` and `langs` are command words: a pattern in `.eli.yml` with one of these names is a fault
- `eli local` does not say that a file is clean after a fault in `.eli.yml`
- The README has `eli cukes`, `eli langs` and the `local` key
- `eli pr` counts a moved file once, also with `diff.renames` off in your git config
- `eli pr` names a shallow clone with no `main` or no merge base, and the `git fetch --unshallow` command to run
- `eli pr` sizes `wip` when `done` is empty or merged into `main`, squash merges too until `main` changes the same lines
- In a folder that is gone, eli names it in one line and exits 2, with no backtrace; `help` still prints
- A `~/.claude/CLAUDE.md` that is a folder says `FILE cannot be read`, not `no global yet`; a gone folder raises the same line in a library call
- eli has no flags: a word that starts with `-` gets `eli has no flags, type eli help` and exit 1; `global` and `pr` with an extra word name the usage, `usage: eli global [spec]` or `usage: eli pr`
- A `.eli.yml` that does not parse names its line, `.eli.yml:3 does not parse`, when Psych gives a line; a wrong class, like a symbol, stays `.eli.yml does not parse`
- A folder where eli reads a file, like `CLAUDE.md`, `SKILL.md` or `CLAUDE.local.NAME.md`, says `PATH cannot be read` and exits 2, with no backtrace
- A folder with no read or no enter right says `PATH cannot be read` and exits 2, with no backtrace, in `eli cukes`, `eli fork`, `eli solo` and `eli idol`
- Where eli checks nothing, it says `nothing to check in PATH` on stderr and exits 0, in `eli cukes`, `eli langs`, `eli fork` and `eli PATH`
- `eli langs` leaves a comment line, and names a `#!` shebang only on line 1
- `eli cukes` and `eli langs` exit 2 for a missing file and for a file that cannot be read, and print all findings first
- `eli rules` with a word too many, like `eli rules core fork`, names the usage, `usage: eli rules [core|fork|local]`, and exits 1
- `eli cukes` and `eli langs` with two paths name the usage, `usage: eli cukes [PATH]` and `usage: eli langs [PATH]`, and exit 1
- A `.eli.yml` that does not parse at the end of the file names the last line, not the line after it

## 0.1.3

- `eli pr` names a file that git does not pair as a move of a deleted file, with the old path, its score, and the advice to put the move and the edit in different PRs
- `cops/` is now `checks/`
- `Eli::Sections` gives the names of the sections of a global and a local
- A section with `bullets` is a list: `local/list` finds a line that is not an item
- A region of the global with its own `bullets` is a list too
- A paragraph in Todo or Rules is now `local/list`, not `local/keyed`
- `Eli::Sections` gives the mark, max and chars of a section that is a list

## 0.1.2

- `Eli/Port` takes one adapter in `lib` for each port, a plain file; a second one is an offense
- A glob in `lib` of `Adapters` is an offense: its files are no adapter, and each says `port X has a glob in lib, name one file`
- `Eli/Port` sees `expand_path` on a class or an object as the `home` port, but not when its path is a string that does not start with `~` and its base is such a string or `__dir__`; a bare `expand_path` is no call of the port
- `Eli/TrivialNew` flags a `def` whose whole body is `X.new` with its own params in order, `self.class.new` or `new` in a `def self.`
- `Eli/Colons` also reports `::` in a superclass; when the parent has the name of the class, it asks for a new name first
- For a lone root name such as `::Bar`, `Eli/Colons` says `no ::, write Bar`
- `Eli/OneClassPerFile` lets an `include` or `extend` of a constant, or an alias, stand above the class in its module
- `Eli::Claude::Local::Rules::Plan::{Bullet, Linelen, Cap}` are now `Eli::Claude::Local::Rules::Plan::{Mark, Width, Bullets}`
- `Eli::Config::Wide` is now `Eli::Config::Utf16`
- `Eli::Claude::Skill::SkillName` is now `Eli::Claude::Skill::Folder`
- `Eli::Claude::Md::Blocks::Block` is now `Eli::Claude::Md::Blocks::Part`
- `Eli::Claude::Local::Rules::Plan::Plans` is now `Eli::Claude::Local::Rules::Plan::Refs`
- `Eli::Claude::Local::Rules::Plans` is now `Eli::Claude::Local::Rules::Refs`
- `Eli::Claude::Patterns::Pattern` is now `Eli::Claude::Patterns::Mask`
- The mixin `FolderFiles` of the folder cops is now `Count`

## 0.1.1

- `Eli/FilesPerFolder` and `Eli/FoldersPerFolder` do not count `spec` by default, it follows the shape of `lib`
- An unknown key of `.eli.yml` says `unknown key`, and an unknown file in `patterns:` says `unknown file`
- `eli global` with no `~/.claude/CLAUDE.md` says where to write it
- `Eli/Colons` finds a shorter name that an outer module does not hide, and leaves a path free when it is already the shortest
- `Eli::Schema::Template` is now `Eli::Config::Template`, `require 'eli/config/template'`, `new` takes `path, rules`, and `sections` takes a path, not a name
- `Eli::Pattern::*` is now `Eli::Claude::Patterns::*`
- `Eli::Pattern::Index` is now `Eli::Claude::Patterns::Index`, `require 'eli/claude/patterns/index'`
- `Eli::Pattern::Orphans` is now `Eli::Claude::Patterns::Orphans`, `require 'eli/claude/patterns/orphans'`
- `Eli::Pattern::Forks` is now `Eli::Claude::Patterns::Forks`, `require 'eli/claude/patterns/forks'`
- `Eli::Pattern::Template` is now `Eli::Claude::Patterns::Pattern`
- `Eli::Md::*` is now `Eli::Claude::Md::*`
- `Eli::Md::Reader::{Block, Containers, Html, Interrupts, Marks}` are now `Eli::Claude::Md::Blocks::{Block, Containers, Html, Interrupts, Marks}`
- `Eli::Md::Reader::{Closer, Flank, Targets}` are now `Eli::Claude::Md::Inline::{Closer, Flank, Targets}`
- `Eli::Md::Reader::Blocks` is now `Eli::Claude::Md::Blocks`
- `Eli::Md::Reader::Inline` is now `Eli::Claude::Md::Inline`
- `Eli::Md::Reader::Text` is now `Eli::Claude::Md::Text`
- `Eli::Kinds::Claude::*` is now `Eli::Claude::*`
- `Eli::Kinds::Claude::Agent::*` is now `Eli::Claude::Skill::*`
- `Eli::Kinds::Claude::Agent` is now `Eli::Claude::Agent`, `require 'eli/claude/agent/naming'`
- `Eli::Kinds::Claude::Agent::Naming` is now `Eli::Claude::Agent::Naming`
- `Eli::Kinds::Claude::Agent::Front` is now `Eli::Claude::Skill::Front`, `new` takes `text, template, names`
- `Eli::Kinds::Claude::{Lint, Scan, Shape}` are now `Eli::Claude::Project::{Lint, Scan, Shape}`
- `Eli::Kinds::Claude::Skills` is now `Eli::Claude::Agent::Skills`
- `Eli::Kinds::Claude::Run` is now `Eli::Claude::Run`, `require 'eli/claude/run'`
- `Eli::Kinds::Local::*` is now `Eli::Claude::Local::*`
- `Eli::Kinds::Local::Checks::*` is now `Eli::Claude::Local::Rules::*`, `hits` is now `offenses`
- `Eli::Kinds::Local::Rules` is now `Eli::Claude::Local::Texts`
- `Eli::Kinds::Local::Hit` is now `Eli::Claude::Local::Offense`, `at` is now `cite`
- `Eli::Kinds::Local::Lint` is now `Eli::Claude::Local::Lint`, `require 'eli/claude/local/lint'`, `new` takes `path, file`
- `Eli::Kinds::Local::Scan` is now `Eli::Claude::Local::Scan`, `new` takes `text, texts, path:, mode:, file:`, `hits` is now `offenses`
- `Eli::Kinds::Local::Checks::Check` is now `Eli::Claude::Local::Rules::Check`, `new` takes `template, file, path`
- `Eli::Kinds::Local::Checks::{Once, Order}` are now `Eli::Claude::Local::Rules::{Once, Order}`, `new` takes `sections, file`
- `Eli::Kinds::Local::Checks::Picks` is now `Eli::Claude::Local::Rules::Picks`, `new` takes `texts, file, path, text, mode`
- `Eli::Kinds::Local::Checks::Plan::{Bullet, Cap, Linelen, Steps}` are now `Eli::Claude::Local::Rules::Plan::{Bullet, Cap, Linelen, Steps}`, `new` takes `texts, file, path`
- `Eli::Kinds::Local::Checks::Plan::Outline` is now `Eli::Claude::Local::Rules::Plan::Outline`, `new` takes `path`
- `Eli::Kinds::Local::Checks::Plan::Picks` is now `Eli::Claude::Local::Rules::Plan::Picks`, `new` takes `texts, file, path, text`
- `Eli::Kinds::Pr::*` is now `Eli::Pr::*`
- `Eli::Kinds::Pr` is now `Eli::Pr::Run`, `require 'eli/pr/run'`
- `Eli::Kinds::Pr::Strays` is now `Eli::Pr::Branches`
- `Eli::Kinds::Pr::Diff` is now `Eli::Pr::Size`
- `Eli::Kinds::Kind` is now `Eli::Claude::Path`, `.of` is now `.file`
- `Eli::Kinds::Hit` is now `Eli::Output::Finding`, `new` takes `line, region, text, file`
- `Eli::Kinds::Order` is now `Eli::Output::Order`
- `Eli::Kinds::Walk` is now `Eli::Claude::Md::Walk`
- `Eli::Ports::{Broken, Disk, Scanner, Utf8, Yaml}` are now `Eli::Config::{Broken, Disk, Scanner, Utf8, Yaml}`
- `Eli::Ports::Git` is now `Eli::Pr::Git`
- `Eli::Ports::Terminal` is now `Eli::Output::Terminal`
- `Eli::Settings::*` is now `Eli::Config::*`
- `Eli::Settings::Config` is now `Eli::Config::Values`
- `Eli::Settings::Patterns` is now `Eli::Config::Words`
- `Eli::Settings::PatternEntry` is now `Eli::Config::Word`
- `Eli::Schema::Checks::{Bullets, Lines, Links}` are now `Eli::Claude::Md::Limits::{Bullets, Lines, Links}`
- `Eli::Schema::Checks::Regions` is now `Eli::Claude::Global::Regions`
- `Eli::Schema::Fault` is now `Eli::Output::Finding`, `new` takes `line, region, text, file`
- `Eli::Schema::TemplateFile` is now `Eli::Config::TemplateFile`, `.data` takes `path`, not a name, and `.path` is gone
- `Eli::Lint` is now `Eli::Claude::Global::Lint`, `Eli::Claude::Local::Lint` and `Eli::Claude::Project::Lint`
- `Eli::Error` is now `Eli::Output::Error`
- `Eli::Wide` is now `Eli::Config::Wide`
- `Eli::Rulebook` is now `Eli::Claude::Local::Rulebook`
- `eli/schema/templates/{agent,global,skill}.yml` are now `eli/claude/agent/agent.yml`, `eli/claude/global/global.yml` and `eli/claude/skill/skill.yml`
- `eli/schema/templates/local.yml` is now `eli/claude/local/local.yml`
- `eli/schema/templates/plan.yml` is now `eli/claude/local/plan.yml`
- `eli/schema/templates/claude.yml` is now `eli/claude/project/claude.yml`
- `eli/schema/templates/pr.yml` is now `eli/pr/pr.yml`
- `Eli::CLI` is in `require 'eli'`, `eli/cli` is gone

## 0.1.0

- `Eli/FilesPerFolder` counts the files and the folders directly in a folder together, 15 is the most. Its message says both, `lib has 16 files and 1 folder, 15 is the most`. `Roots` and `Skip` come from the config, a skipped folder is not checked but the folders below it are, and a root that does not exist is no offense.
- `Eli/FoldersPerFolder` counts the folders directly in a folder, 7 is the most. Its message says `lib/eli has 10 folders, 7 is the most`. `Roots` and `Skip` work as in `Eli/FilesPerFolder`.
- An empty folder is no folder for `Eli/FilesPerFolder` and `Eli/FoldersPerFolder`: a folder counts only if a file sits somewhere below it.
- `Eli::Ports` holds disk, terminal, utf8, yaml, broken, scanner and git
- `Eli::Md::Reader` is the markdown reader, it was `Eli::Local::Reader`
- `Eli::Schema` holds the templates and their checks; `require 'eli/template'` is now `require 'eli/schema/template'`
- A broken template gives one clear line, not a stack trace
- `Eli::Kinds` holds claude with agent, local and pr
- `Eli::Fork` is gone: `Fork::Index`, `Fork::Orphans` and `Fork::Folder` are now `Pattern::Index`, `Pattern::Orphans` and `Pattern::Forks`
- The cops for folders, ports and specs are in `cops/folder`, `cops/port` and `cops/spec`, the names of the cops stay: `cops/port.rb` is now `cops/port/port.rb`, `rubocop.yml` has all the new paths

## 0.0.3

- `eli plans/NAME/FILE.md` checks a plan file: `## Why`, `## Steps` and `## Done`, each one time, in that order, each with at least one row, and no other `##` heading.
- A plan has up to 3 bullets in `## Why`, 10 in `## Steps` and 5 in `## Done`. A bullet is a dash, 200 characters or fewer.
- A step in `## Steps` is a checkbox, `- [ ] `.
- A plan is 100 lines or fewer.
- `eli CLAUDE.local.NAME.md` says `plans/NAME/FILE.md has no Plans row` for a plan file in the fork's `plans/` folder with no row under `## Plans`.
- `Eli/Port` finds calls and values outside the adapter of nine ports (commands, disk, terminal, clock, env, home, processes, network, random), all on by default. `Ports` picks them and `Adapters` names the files.
- `Eli/Colons` finds each outermost `A::B` path, off by default, turned on per folder with `Enabled: true` and `Include`. An `Outside` name in an adapter of `Eli/Port` is free. Its message says to include the module or to alias the name, and it lets one-line aliases at the top of a class or module, and `self::NAME` and `self.class::NAME`, be, and `include A::B` or `extend A::B` at the top, and in a spec `described_class::NAME`. In a spec, only a path that starts with a module around it is reported, with its short name. A parent class keeps its path. A script with no module around names any path.
- Specs may stand in the module of their subject: `Eli/HandStub` lets it be, `Eli/RealObject` finds a real object by its short name, `Metrics/ModuleLength` and `Metrics/ClassLength` leave the specs out.

## 0.0.2

- `eli CLAUDE.md` runs in ruby, also with a `.eli.yml` in the folder, a parent or `~/.claude/skills`.
- eli is ruby only: a word it does not run gives one line and exit 1
- `eli rules` prints the local rules in ruby: `eli rules core`, `eli rules fork` and `eli rules local`. An unknown name is an error on stderr, exit 2.
- `eli local` runs in ruby: `eli local`, `eli local FILE...`, `eli local fork NAME`, `eli local role FILE...` and `eli local gig FILE...`.
- `eli global` takes any section by default. 0.0.1 required the Core rules and refused other names.
- A `global:` key in `~/.claude/.eli.yml` sets the regions and the limits of `eli global`.
- A region can have a number for a name.
- A broken or unreadable `.eli.yml` is a clean error, exit 2.
- A `.eli.yml` link to nothing or to itself is a clean error, exit 2.
- A file that starts with a UTF-16 mark is not UTF-8: one line, exit 2, the other files are still checked.
- A folder named `.eli.yml` is no config.
- A fork's plan can be in `plans/<fork>/` beside the local or in `~/.claude/plans/`.
- `eli global` and `eli pr` read UTF-8 in any locale. 0.0.1 counted accents as bytes and crashed on an accented branch.
- `eli help` prints the usage line in ruby, exit 0.
- `eli FILE` and `eli FOLDER` check skill files: frontmatter, sections, steps, bullets and links.
- `eli agents/NAME.md` checks an agent file.
- `Eli::Template.sections('local')` gives the section names of a template to other gems.
- A broken or looping link to a `SKILL.md` gives a finding: `SKILL.md cannot be read`, exit 2.
- `eli solo`, `eli idol` and `eli fork` check that a folder has the files of the pattern; your own patterns go in `patterns` of `.eli.yml`.
- The limits are keys in `.eli.yml`.
- `eli local` reads a row over more than one line to its end.
- `eli local`: text that is not a row under `## Todo`, `## Rules` or a fork's `## Plans` is a finding.
- `eli local`: a key with a date gives one finding, unless its words have a date too.
- `## Plans` and `## Cards` are known sections of a local, optional, after `## Todo`.
- A local with only its heading passes `eli local role` and `eli local gig`.
- `eli local FOLDER` with no local says `no file FOLDER/CLAUDE.local.md`, exit 2.
- The findings of `eli local` say the repair, for example `has a date, cut it`.
- `eli pr` with no `git` on the PATH says `git is not installed` on stderr, exit 2.
- `eli pr` says when its `git diff` fails: one line on stderr, exit 2, not a clean PR.
- `eli pr` gives the reason when git refuses a repo, as `git: <reason>`, exit 2. Only "not a git repository" is "not a git repo".
- `eli pr` compares the branches, not a tag with the same name as `main`, `wip` or `done`.
- A pattern file is linted by the kind of its slot: the slot kind is for patterns, not any path.

## 0.0.1

- `eli pr` checks the branches and the size of `wip` and `done`.
- `eli global` checks `~/.claude/CLAUDE.md` for lines, bullets and links.
