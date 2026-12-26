module Eli
  module Kind
    ROWS = {
      skill: %r{(\A|/)SKILL\.md\z},
      claude: %r{(\A|/)CLAUDE\.md\z},
      local: %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z},
      agent: %r{(\A|/)agents/[^/]+\.md\z}
    }.freeze

    def self.of(path)
      ROWS.find { |_, pattern| pattern.match?(path) }&.first
    end
  end
end
