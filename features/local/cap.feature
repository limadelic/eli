Feature: Cap

  Rule: a local has at most 10 todos

    @local:lines/manytodos
    Scenario: more than 10 todos is reported
      * > cat CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - todo 1: write a cuke
        - todo 2: write a cuke
        - todo 3: write a cuke
        - todo 4: write a cuke
        - todo 5: write a cuke
        - todo 6: write a cuke
        - todo 7: write a cuke
        - todo 8: write a cuke
        - todo 9: write a cuke
        - todo 10: write a cuke
        - todo 11: write a cuke

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:17 local/cap over 10 todos
        """

  Rule: a local has at most 10 plans and 10 cards

    @local:lines/manyplanscards
    Scenario: more than 10 plans and cards is reported
      * > cat CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Plans

        - plan 1: what it is, ~/plans/one.md
        - plan 2: what it is, ~/plans/two.md
        - plan 3: what it is, ~/plans/three.md
        - plan 4: what it is, ~/plans/four.md
        - plan 5: what it is, ~/plans/five.md
        - plan 6: what it is, ~/plans/six.md
        - plan 7: what it is, ~/plans/seven.md
        - plan 8: what it is, ~/plans/eight.md
        - plan 9: what it is, ~/plans/nine.md
        - plan 10: what it is, ~/plans/ten.md
        - plan 11: what it is, ~/plans/eleven.md

        ## Cards

        - card 1: what it is
        - card 2: what it is
        - card 3: what it is
        - card 4: what it is
        - card 5: what it is
        - card 6: what it is
        - card 7: what it is
        - card 8: what it is
        - card 9: what it is
        - card 10: what it is
        - card 11: what it is

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:17 local/cap over 10 plans
        $HOME/.claude/skills/CLAUDE.local.md:31 local/cap over 10 cards
        """
