Feature: File

  Rule: a SKILL.md file is a word

    @local:skill/wrongname
    Scenario: the file that is the word is checked
      * > cd mars
      * > eli SKILL.md
        """
        SKILL.md:2 name pluto is not its folder mars
        """
