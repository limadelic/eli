Feature: Agent

  Agent checks an agent file: each value and key is read at its line, a merge key gives its fields, and the body follows the rules of a skill. An agent in its own folder checks its skills. An agent with no name, a name with a colon or a missing skill is named.

  Rule: the shipped front matter limits of an agent hold

    @local:agentlimit
    Scenario: an agent name or description one over its limit is reported, and one at it is not
      * > eli agents
        """
        agents/descover.md:3 description 1025 > 1024
        agents/nameover.md:2 name 257 > 256
        """

  Rule: an agent obeys the body rules of a skill

    @local:agentbody
    Scenario: an agent obeys the body rules of a skill
      * > cat .eli.yml
        """
        sections: 1
        """
      * > cat agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        ---
        ## a

        * one

        ## b
        """
      * > eli agents
        """
        agents/mars.md:7 bullet * must be -
        agents/mars.md:9 sections 2 > 1, cut or merge 1
        """

  Rule: an agent is checked from its own folder

    @local:agentfolder
    Scenario: the agents folder is the target
      * > cd agents
      * > eli .
        """
        mars.md:1 name missing
        """

  Rule: an agent is run from its own folder and checks its skills

    @local:needy/agent
    Scenario: an agent given by its name from its own folder checks its skills
      * > cd moon/.claude/agents
      * > cat mars.md
        """
        ---
        name: mars
        description: x
        skills:
          - pluto
        ---
        """
      * > eli mars.md
        """
        mars.md:5 skills pluto does not exist
        """

  Rule: eli . checks an agent md file and skips the other md files

    @local:skipnotes
    Scenario: eli . checks an agent md file beside a notes md file that is skipped
      * > eli .
        """
        agents/x.md:1 name missing
        """

  Rule: a value that is not a string, or too long, is reported at its line

    @local:agentvalues
    Scenario: values of an agent front matter are reported at their lines
      * > eli agents
        """
        agents/aliasbombdesc.md:6 description is not a string
        agents/aliasbombname.md:5 name is not a string
        agents/aliasdescmap.md:5 description is not a string
        agents/aliasnamelen.md:3 name 257 > 256
        agents/desclist.md:3 description is not a string
        agents/descmap.md:3 description is not a string
        agents/foldedlong.md:3 description 1025 > 1024
        agents/namelist.md:2 name is not a string
        agents/namemap.md:2 name is not a string
        """

  Rule: a key that is an alias, a merge, or quoted or spaced is read at its line

    @local:agentkeys
    Scenario: keys of an agent front matter are read at their lines
      * > eli agents
        """
        agents/aliaskey.md:4 name 257 > 256
        agents/quoteddesc.md:3 description 1100 > 1024
        agents/quotedname.md:3 name is not a string
        agents/spaceddesc.md:3 description is not a string
        """

    @local:agentmerge
    Scenario: a merge key gives its fields and no finding
      * > cat agents/mergekey.md
        """
        ---
        base: &b
          name: mars
          description: Fixture.
        <<: *b
        ---
        """
      * > eli agents

  Rule: a line end, a byte order mark and a tag keep the line and hide no field

    @local:agentlines
    Scenario: line ends, a byte order mark and tags are read at their lines
      * > eli agents
        """
        agents/bomdash.md:2 name -mars starts with a dash
        agents/crlfcolon.md:2 name mars:sol has a colon
        agents/tagnoname.md:2 frontmatter has a tag !!float, eli takes no tags
        agents/tagorder.md:2 frontmatter has a tag !!str, eli takes no tags
        agents/tagorder.md:3 frontmatter has a tag !!float, eli takes no tags
        """

  Rule: an agent name has no colon

    @local:agentcolon
    Scenario: an agent name with a colon is reported
      * > cat agents/pluto.md
        """
        ---
        name: "mars:sol"
        description: Fixture.
        ---
        """
      * > eli agents
        """
        agents/pluto.md:2 name mars:sol has a colon
        """

  Rule: the skills of an agent exist

    @local:agentskills
    Scenario: a skill that does not exist is reported
      * > cat mars/.claude/agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - pluto
          - sol
        ---
        """
      * > cat mars/.claude/skills/sol/SKILL.md
        """
        ---
        name: sol
        description: Fixture.
        ---
        """
      * > eli mars
        """
        mars/.claude/agents/mars.md:5 skills pluto does not exist
        """

  Rule: an agent file given by its path is checked by the agent name rule

    @local:agentcolon
    Scenario: an agent file given by its path with a colon in its name is reported
      * > eli agents/pluto.md
        """
        agents/pluto.md:2 name mars:sol has a colon
        """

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
