@todo
Feature: Merge

  Background:
    * > touch short/SKILL.md
      """
      ---
      name: short
      description: Fixture.
      ---
      """

  Scenario: the config of the folder wins over the config above it
    * > touch .eli.yml
      """
      steps: 5
      """
    * > touch proj/.eli.yml
      """
      steps: 1
      """
    * > touch proj/mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two
      """
    * > cd proj
    * > eli mix
      """
      mix/SKILL.md:8 steps 2 > 1
      """

