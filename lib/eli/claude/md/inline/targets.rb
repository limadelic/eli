require_relative 'lexer'

module Eli
  module Claude
    module Md
      class Inline
        module Targets
          TITLE = /\s+(?:"[^"]*"|'[^']*'|\([^()]*\))/
          DEST = %r{<[^<>\n]*>|(?:\\.|[^\s()\\]|\([^\s()]*\))*}
          TEXT = /(?:\\.|`[^`]*`|[^\[\]\\`]|`|\[[^\[\]]*\])*/
          PATTERN = %r{\[(#{TEXT})\]\(\s*(#{DEST})(?:#{TITLE})?\s*\)}m

          def self.scan(text) = Lexer.new(text, 0, PATTERN).tokens

          def self.of(tokens)
            tokens.flat_map { |kind, *rest| hit(kind, *rest) }
          end

          def self.hit(kind, value = nil, dest = nil, start = nil)
            return [[dest, start]] if kind == :link

            kind == :wrap ? of(value) : []
          end
        end
      end
    end
  end
end
