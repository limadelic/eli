module Eli
  module Claude
    module Patterns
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
          ],
          'fork' => [
            [:local, 'CLAUDE.local.{name}.md']
          ]
        }.freeze

        def self.known?(word, names = {})
          WORDS.key?(word) || names.key?(word)
        end

        def self.of(word, names = {})
          return WORDS.fetch(word) unless names.key?(word)

          names[word].map { |kind, path| [kind.to_sym, path] }
        end
      end
    end
  end
end
