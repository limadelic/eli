module Eli
  module Pattern
    module Table
      WORDS = {
        'solo' => [
          [:claude, 'CLAUDE.md'],
          [:skill, '.claude/skills/{name}/SKILL.md'],
          [:agent, '.claude/agents/{name}.md']
        ],
        'idol' => [
          [:claude, 'CLAUDE.md'],
          [:agent, '.claude/agents/{name}.md']
        ]
      }.freeze

      def self.known?(word)
        WORDS.key?(word)
      end

      def self.of(word)
        WORDS.fetch(word)
      end
    end
  end
end
