Feature: Limits

  Limits checks the size of a local: its todos, plans, cards and rules, and the length of its rows. A link counts by its label only, and a nested row is not measured.

  Rule: a local has at most 10 todos

    @local:manytodos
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

    @local:manyplanscards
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

  Rule: a bare dash row is a todo; a rule over the limit is reported

    @local:overrules
    Scenario: a bare dash todo and the rule over the limit are reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        - mars1: moon
        - mars2: moon
        - mars3: moon
        - mars4: moon
        - mars5: moon
        - mars6: moon
        - mars7: moon
        - mars8: moon
        - mars9: moon
        - mars10: moon
        -

        ## Rules

        - mars1: moon
        - mars2: moon
        - mars3: moon
        - mars4: moon
        - mars5: moon
        - mars6: moon
        - mars7: moon
        - mars8: moon
        - mars9: moon
        - mars10: moon
        - mars11: moon
        - mars12: moon
        - mars13: moon
        - mars14: moon
        - mars15: moon
        - mars16: moon
        - mars17: moon
        - mars18: moon
        - mars19: moon
        - mars20: moon
        - mars21: moon
        - mars22: moon
        - mars23: moon
        - mars24: moon
        - mars25: moon
        - mars26: moon
        - mars27: moon
        - mars28: moon
        - mars29: moon
        - mars30: moon
        - mars31: moon
        - mars32: moon
        - mars33: moon
        - mars34: moon
        - mars35: moon
        - mars36: moon
        - mars37: moon
        - mars38: moon
        - mars39: moon
        - mars40: moon
        - mars41: moon
        - mars42: moon
        - mars43: moon
        - mars44: moon
        - mars45: moon
        - mars46: moon
        - mars47: moon
        - mars48: moon
        - mars49: moon
        - mars50: moon
        - mars51: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:13 local/cap over 10 todos
        $HOME/.claude/skills/CLAUDE.local.md:13 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:67 local/cap over 50 rules
        """

  Rule: a row is short

    @local:rowlimit
    Scenario: a long row is reported
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: word word word word word word word word word
        - sol: word word word word word word
          word word word
        - moon: main lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 40 characters, cut 9
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 40 characters, cut 9
        """

    @local:rowdefault
    Scenario: with no local key a row over 200 characters is reported
      * > grep -c '.\{201\}' CLAUDE.local.md
        """
        1
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 200 characters, cut 4
        """

  Rule: a local has at most 50 rules, and a nested item is no rule

    @local:fiftyrules
    Scenario: 50 rules with a nested item are not over the limit
      * > cat CLAUDE.local.md
        """
        ## Rules

        - mars1: moon
        - mars2: moon
        - mars3: moon
        - mars4: moon
        - mars5: moon
        - mars6: moon
        - mars7: moon
        - mars8: moon
        - mars9: moon
        - mars10: moon
        - mars11: moon
        - mars12: moon
        - mars13: moon
        - mars14: moon
        - mars15: moon
        - mars16: moon
        - mars17: moon
        - mars18: moon
        - mars19: moon
        - mars20: moon
        - mars21: moon
        - mars22: moon
        - mars23: moon
        - mars24: moon
        - mars25: moon
        - mars26: moon
        - mars27: moon
        - mars28: moon
        - mars29: moon
        - mars30: moon
        - mars31: moon
        - mars32: moon
        - mars33: moon
        - mars34: moon
        - mars35: moon
        - mars36: moon
        - mars37: moon
        - mars38: moon
        - mars39: moon
        - mars40: moon
        - mars41: moon
        - mars42: moon
        - mars43: moon
        - mars44: moon
        - mars45: moon
        - mars46: moon
        - mars47: moon
        - mars48: moon
        - mars49: moon
          - sol: nested sub row
        - mars50: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:52 local/keyed must be "- <key>: <words>"
        """

  Rule: at most 10 todos; a fence or a star row is no todo

    @local:tentodos
    Scenario: 10 todos with a fence and a star row are not over the limit
      * > cat CLAUDE.local.md
        """
        ## Riley

        - riley1: moon
        - riley2: moon
        - riley3: moon
        - riley4: moon
        - riley5: moon
        - riley6: moon
        - riley7: moon
        - riley8: moon
        - riley9: moon
        - riley10: moon
        - riley11: moon

        ## Todo

        - mars1: moon
        - mars2: moon
        - mars3: moon
        - mars4: moon
        - mars5: moon
        - mars6: moon
        - mars7: moon
        - mars8: moon
        - mars9: moon
        - mars10: moon
        ```
        - mars: moon
        - mars: moon
        ```

        * mars: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:27 local/list "Todo" is a list, this line is not an item
        $HOME/.claude/skills/CLAUDE.local.md:32 bullet * must be -
        """

  Rule: a link counts by its label only

    @local:linklimit
    Scenario: a long target is not counted and a long label is cut
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: [xxxxxxxxxx](https://example.com/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa)
        - sol: [xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx](https://example.com/moon)
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 40 characters, cut 5
        """

  Rule: a nested row is not measured

    @local:nestlimit
    Scenario: a nested row over the limit gets no length line
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: main lane
          - sol: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

    @local:starlong
    Scenario: a star row over the limit is reported
      * > cut -c 1-60 CLAUDE.local.md
        """
        ## Rules

        * kld: word word word word word word word word word word wor
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 bullet * must be -
        CLAUDE.local.md:3 local/linelen over 200 characters, cut 4
        """
