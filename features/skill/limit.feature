Feature: Limit

  Rule: the shipped front matter limits of an agent hold

    @local:skill/limit/agentlimit
    Scenario: an agent name or description one over its limit is reported, and one at it is not
      * > eli agents
        """
        agents/descover.md:3 description 1025 > 1024
        agents/nameover.md:2 name 257 > 256
        """

  Rule: the shipped front matter limits of a skill hold

    @local:skill/limit/skilllimit
    Scenario: a skill name or description one over its limit is reported, and one at it is not
      * > eli *
        """
        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/SKILL.md:2 name 65 > 64
        descover/SKILL.md:3 description 1025 > 1024
        """
