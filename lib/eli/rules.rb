module Eli
  module Rules
    SHARED = [
      '- Each ruling is one line: "- <key>: <clean words>".',
      "- A key is 1 to #{Limits::KEY} words.",
      "- A row in Todo or Rules has #{Limits::ROW} characters or fewer.",
      '- A ruling has no date.',
      '- A ruling does not say "the human".',
      '- A ruling has no swearing.',
      '- A key is used one time in its section. ' \
      'A new ruling with the same key replaces the old line.',
      "- Todo has #{Limits::TODO} rows or fewer. " \
      "Rules has #{Limits::RULES} rows or fewer."
    ]
    SHAPE = '- A core starts with "## Locals" when it has forks. ' \
            'Then "## Riley", "## Todo" and "## Rules", in that order.'
    FORK = '- A fork starts with "## Riley". ' \
           'Then "## Todo" and "## Rules", in that order.'
    PLANS = "- Each [key] in the riley or todo needs a Plans row, " \
            "and each row's file is under plans/<fork>/."
    ONCE = '- Each section is used one time.'
    LOCALS = '- Each "## Locals" row is ' \
             '"- <fork name>: <absolute path to an .md>".'
    ROLE = '- Only an idol or core local has a role line, ' \
           'and it must have one (eli local role).'
    GIG = '- An idol or core local has a gig line, a solo may, ' \
          'a fork never (eli local gig needs one).'

    LISTS = {
      'core' => [*SHARED, SHAPE, ONCE, LOCALS, GIG],
      'fork' => [*SHARED, FORK, PLANS, ONCE, GIG],
      'local' => [*SHARED, SHAPE, FORK, ONCE, LOCALS, ROLE, GIG]
    }

    def self.lines(kind)
      LISTS.fetch(kind)
    end
  end
end
