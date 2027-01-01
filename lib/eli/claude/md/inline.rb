require_relative 'inline/lexer'
require_relative 'inline/targets'

module Eli
  module Claude
    module Md
      class Inline
        WRAPS = %i[wrap link].freeze

        def self.plain(text)
          Lexer.new(text).tokens.map { |kind, value| spell(kind, value) }.join
        end

        def self.words(text)
          Lexer.new(text).tokens.map { |kind, value| top(kind, value) }.join
        end

        def self.targets(text)
          Targets.of(Targets.scan(text))
        end

        def self.spell(kind, value = nil, *)
          return value.map { spell(*_1) }.join if WRAPS.include?(kind)

          { break: ' ', image: '' }.fetch(kind, value)
        end

        def self.top(kind, value)
          %i[wrap link image].include?(kind) ? '' : spell(kind, value)
        end
      end
    end
  end
end
