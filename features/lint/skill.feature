Feature: Skill

  Skill checks a SKILL.md: its name is its folder name, and its name and description are present and within their limits. A SKILL.md in an agents folder or in its own folder is silent when its skill is missing.

  Rule: the shipped front matter limits of a skill hold

    @local:skilllimit
    Scenario: a skill name or description one over its limit is reported, and one at it is not
      * > ls
        """
        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        descat
        descover
        """
      * > eli *
        """
        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/SKILL.md:2 name 65 > 64
        descover/SKILL.md:3 description 1025 > 1024
        """

  Rule: a SKILL.md file is a word

    @local:wrongname
    Scenario: the file that is the word is checked
      * > ls mars
        """
        SKILL.md
        """
      * > cd mars
      * > eli SKILL.md
        """
        SKILL.md:2 name pluto is not its folder mars
        """

  Rule: a skill has a name and a description

    @local:noname
    Scenario: an empty skill is reported
      * > cat wide/SKILL.md
      * > eli wide
        """
        wide/SKILL.md:1 description missing
        wide/SKILL.md:1 name missing
        """

  Rule: a skill name is its folder name

    @local:wrongname
    Scenario: a name that is not its folder name is reported
      * > cat mars/SKILL.md
        """
        ---
        name: pluto
        description: Fixture.
        ---
        """
      * > eli mars
        """
        mars/SKILL.md:2 name pluto is not its folder mars
        """

  Rule: a skill with no name or description is reported

    @local:moon
    Scenario: a skill with no name or description is reported
      * > ls
        """
        agents
        CLAUDE.md
        mars
        moon
        notes.md
        other.md
        SKILL.md
        solo
        """
      * > eli CLAUDE.md SKILL.md
        """
        SKILL.md:1 description missing
        SKILL.md:1 name missing
        """

  Rule: a SKILL.md in an agents folder does not check skills

    @local:agentneedy
    Scenario: a SKILL.md in an agents folder with a missing skill is silent
      * > ls .claude/agents
        """
        SKILL.md
        """
      * > cd .claude/agents
      * > cat SKILL.md
        """
        ---
        name: agents
        description: x
        skills:
          - pluto
        ---
        """
      * > eli SKILL.md

  Rule: a SKILL.md in its own folder does not check its skills

    @local:needy/skill
    Scenario: a SKILL.md in its own folder with a missing skill is silent
      * > cat moon/SKILL.md
        """
        ---
        name: moon
        description: x
        skills:
          - pluto
        ---
        """
      * > eli moon/SKILL.md
