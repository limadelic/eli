Feature: Files

  Rule: a file that eli does not run is named

    @local:moon
    Scenario: a file that eli does not run is named
      * > eli notes.md
        """
        eli does not run "notes.md"
        """
      * > eli notes.md other.md
        """
        eli does not run "notes.md"
        eli does not run "other.md"
        """

    @local:moon
    Scenario: a file with no rules beside one that runs is silent
      * > cat CLAUDE.md
        """
        - one
        """
      * > eli CLAUDE.md notes.md

    @local:moon
    Scenario: a missing file is named
      * > eli notes.md nope.md
        """
        no file nope.md, check the path
        """
      * > eli CLAUDE.md nope.md nothere.md
        """
        no file nope.md, check the path
        no file nothere.md, check the path
        """

  Rule: a folder with no md file is checked

    @local:moon
    Scenario: solo names the files that an empty folder lacks
      * > eli solo moon
        """
        moon solo/claude has no file CLAUDE.md
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """

    @local:moon
    Scenario: a folder with no md file names nothing to check
      * > ls agents
        """
        notes.txt
        """
      * > eli agents
        """
        nothing to check in agents
        """

    @local:moon
    Scenario: a clean folder is silent
      * > cat solo/CLAUDE.md
        """
        # Solo
        """
      * > eli ./solo

  Rule: an agent with no name is named

    @local:agentfolder
    Scenario: an agent with no name is named
      * > eli ./agents
        """
        ./agents/mars.md:1 name missing
        """
      * > eli agents/
        """
        agents/mars.md:1 name missing
        """

  Rule: a SKILL.md in an agents folder is checked as a skill

    @local:agentskill
    Scenario: a SKILL.md in an agents folder takes the skill name rule
      * > cd agents
      * > eli SKILL.md
        """
        SKILL.md:2 name pluto is not its folder agents
        """

  Rule: a skill with no name or description is named

    @local:moon
    Scenario: a skill with no name or description is named
      * > eli CLAUDE.md SKILL.md
        """
        SKILL.md:1 description missing
        SKILL.md:1 name missing
        """
