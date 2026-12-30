require_relative '../config/disk'

module Eli
  module Claude
    module Path
      Disk = Config::Disk
      ROWS = {
        skill: %r{(\A|/)SKILL\.md\z},
        claude: %r{(\A|/)CLAUDE\.md\z},
        local: %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z},
        agent: %r{(\A|/)agents/[^/]+\.md\z},
        plan: %r{(\A|/)plans/[^/]+/[^/]+\.md\z}
      }.freeze

      def self.file(path)
        full = Disk.expand(path)
        ROWS.find { |_, pattern| pattern.match?(full) }&.first
      end
    end
  end
end
