Feature: Front matter findings at their lines

  Rule: the shipped front matter limits of an agent hold

    @local:agentlimit
    Scenario: an agent name or description one over its limit is reported, and one at it is not
      * > eli agents
        """
        agents/descover.md:3 description 1025 > 1024
        agents/nameover.md:2 name 257 > 256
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
