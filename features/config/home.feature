@todo
Feature: Home

  Background:
    * > touch ~/work/moon/SKILL.md
      """
      ---
      name: moon
      description: Fixture.
      ---
      ## a

      - one
      - two
      """
    * > cd ~/work

  Scenario: the home config is used from another folder
    * > touch ~/.eli.yml
      """
      steps: 1
      """
    * > eli moon
      """
      moon/SKILL.md:8 steps 2 > 1
      """

  Scenario: the config of the folder wins over the home config
    * > touch ~/.eli.yml
      """
      steps: 5
      """
    * > touch ~/work/.eli.yml
      """
      steps: 1
      """
    * > eli moon
      """
      moon/SKILL.md:8 steps 2 > 1
      """
