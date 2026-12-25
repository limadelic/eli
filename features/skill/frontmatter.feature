@todo
Feature: Frontmatter

  Rule: a skill has a name and a description

    @local:noname
    Scenario: an empty skill is reported
      * > cat wide/SKILL.md
      * > eli wide
        """
        wide/SKILL.md:1 description missing
        wide/SKILL.md:1 name missing
        """
