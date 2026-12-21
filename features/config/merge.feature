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

  Scenario: the config flag wins over the config of the folder
    * > touch .eli.yml
      """
      steps: 5
      """
    * > touch flag.yml
      """
      steps: 1
      """
    * > touch mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two
      """
    * > eli --config flag.yml mix
      """
      mix/SKILL.md:8 steps 2 > 1
      """

  Scenario: keys from two configs add up
    * > touch .eli.yml
      """
      sections: 2
      """
    * > touch flag.yml
      """
      steps: 1
      """
    * > touch mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two

      ## b

      ## c
      """
    * > eli --config flag.yml mix
      """
      mix/SKILL.md:8 steps 2 > 1
      mix/SKILL.md:12 sections 3 > 2
      """
