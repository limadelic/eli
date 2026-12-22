Feature: Exit

  Scenario: a clean file exits 0
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > eli CLAUDE.local.md
      """
      """
    * > echo $?
      """
      0
      """

  Scenario: a finding exits 1
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: the human asked
      """
    * > eli CLAUDE.local.md
      """
      CLAUDE.local.md:3 local/nohuman names the human
      """
    * > echo $?
      """
      1
      """

  Scenario: a usage error exits 2
    * > eli local fork
      """
      usage: eli local [fork <name>]
      """
    * > echo $?
      """
      2
      """

  Scenario: a missing file exits 2
    * > eli nothere.md
      """
      no file nothere.md
      """
    * > echo $?
      """
      2
      """

  Scenario: a config that does not parse exits 2
    * > touch .eli.yml
      """
      a: [unclosed
      """
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > eli CLAUDE.local.md
      """
      .eli.yml does not parse
      """
    * > echo $?
      """
      2
      """

  Scenario: an unreadable config exits 2
    * > touch .eli.yml
      """
      steps: 3
      """
    * > chmod 000 .eli.yml
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > eli CLAUDE.local.md
      """
      .eli.yml cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a config that is not a map exits 2
    * > touch .eli.yml
      """
      hello
      """
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > eli CLAUDE.local.md
      """
      .eli.yml is not a map
      """
    * > echo $?
      """
      2
      """

  Scenario: a flag exits 2
    * > eli --rules local
      """
      usage: eli takes no flags, use local, rules, skill or <pattern>
      """
    * > echo $?
      """
      2
      """

  Scenario: a named local with hits exits 1
    * > touch notes.md
      """
      Fixture.

      - main lane here
      """
    * > eli local notes.md
      """
      notes.md:3 local/keyed must be "- <key>: <words>"
      notes.md:3 local/shape row is under no section, use "## Locals", "## Riley", "## Todo" or "## Rules"
      """
    * > echo $?
      """
      1
      """

  Scenario: a solo with a missing file exits 1
    * > touch .eli.yml
      """
      patterns:
        solo:
          claude: CLAUDE.md
          skill: .claude/skills/{name}/SKILL.md
          agent: .claude/agents/{name}.md
      """
    * > touch moon/CLAUDE.md
      """
      # Moon
      """
    * > eli solo moon
      """
      moon solo/skill has no file .claude/skills/moon/SKILL.md
      """
    * > echo $?
      """
      1
      """

  Scenario: a pattern run with a broken config exits 2
    * > touch .eli.yml
      """
      width: [
      """
    * > touch moon/CLAUDE.md
      """
      # Moon
      """
    * > eli solo moon
      """
      .eli.yml does not parse
      """
    * > echo $?
      """
      2
      """

  Scenario: a pattern run on the root folder exits 2
    * > eli solo /
      """
      usage: solo needs a named folder
      """
    * > echo $?
      """
      2
      """

  Scenario: a pattern run on a missing folder exits 2
    * > eli idol mars
      """
      usage: mars is not a folder
      """
    * > echo $?
      """
      2
      """

  Scenario: a bad pattern entry exits 2
    * > touch .eli.yml
      """
      patterns: duo
      """
    * > touch moon/CLAUDE.md
      """
      # Moon
      """
    * > eli solo moon
      """
      .eli.yml patterns: is not a map
      """
    * > echo $?
      """
      2
      """

  Scenario: a solo with a hit exits 1
    * > touch moon/CLAUDE.md
      """
      # Moon
      """
    * > touch moon/.claude/skills/moon/SKILL.md
      """
      ---
      name: moon
      ---
      """
    * > touch moon/.claude/agents/moon.md
      """
      ---
      name: moon
      description: Fixture.
      ---
      """
    * > eli solo moon
      """
      moon/.claude/skills/moon/SKILL.md:1 description missing
      """
    * > echo $?
      """
      1
      """

  Scenario: a fork run with a missing fork local exits 1
    * > touch moon/CLAUDE.local.md
      """
      ## Locals
      - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
      """
    * > eli fork moon
      """
      moon fork/local has no file CLAUDE.local.nova.md
      """
    * > echo $?
      """
      1
      """

  Scenario: an unreadable file exits 2
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > chmod 000 CLAUDE.local.md
    * > eli CLAUDE.local.md
      """
      CLAUDE.local.md cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a fork run with an unreadable local exits 2
    * > touch moon/CLAUDE.local.md
      """
      ## Locals
      - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
      """
    * > chmod 000 moon/CLAUDE.local.md
    * > eli fork moon
      """
      moon/CLAUDE.local.md cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a pattern run with an unreadable file exits 2
    * > touch moon/CLAUDE.md
      """
      # Moon

      * moon
      """
    * > touch moon/.claude/skills/moon/SKILL.md
      """
      ---
      name: moon
      description: Fixture.
      ---
      """
    * > chmod 000 moon/.claude/skills/moon/SKILL.md
    * > eli solo moon
      """
      moon/.claude/skills/moon/SKILL.md cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a pattern run with a folder that cannot be read exits 2
    * > touch .eli.yml
      """
      patterns:
        solo:
          agent: .claude/agents/{name}.md
      """
    * > touch moon/.claude/agents/moon.md
      """
      ---
      name: moon
      description: Fixture.
      ---
      """
    * > chmod 000 moon/.claude
    * > eli solo moon
      """
      moon/.claude cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a pattern run with an unknown rule exits 2
    * > touch .eli.yml
      """
      bogus: 1
      """
    * > touch moon/CLAUDE.md
      """
      # Moon

      * moon
      """
    * > eli solo moon 2>/dev/null
      """
      moon/CLAUDE.md:3 bullet * > -
      """
    * > echo $?
      """
      2
      """

  Scenario: a folder that cannot be read exits 2
    * > touch CLAUDE.md
      """
      # Moon

      * moon
      """
    * > touch locked/notes.txt
      """
      moon
      """
    * > chmod 000 locked
    * > eli .
      """
      ./locked cannot be read
      """
    * > echo $?
      """
      2
      """

  Scenario: a walk on a symlink loop exits 1
    * > touch CLAUDE.md
      """
      # Moon

      * moon
      """
    * > ln -s . nova
    * > eli .
      """
      ./CLAUDE.md:3 bullet * > -
      """
    * > echo $?
      """
      1
      """

  Scenario: a folder that cannot be entered exits 2
    * > touch nox/SKILL.md
      """
      ---
      name: nox
      description: Fixture.
      ---
      """
    * > chmod 644 nox
    * > eli .
      """
      ./nox cannot be read
      """
    * > echo $?
      """
      2
      """
