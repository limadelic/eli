module Eli
  module Local
    module Reader
      def self.title(...) = Targets.title(...)

      module Targets
        TITLE = /\s+(?:"[^"]*"|'[^']*'|\([^()]*\))/
        DEST = %r{<[^<>\n]*>|(?:\\.|[^\s()\\]|\([^\s()]*\))*}
        TEXT = /(?:\\.|`[^`]*`|[^\[\]\\`]|`|\[[^\[\]]*\])*/
        PATTERN = %r{\[(#{TEXT})\]\(\s*(#{DEST})(?:#{TITLE})?\s*\)}m

        def self.title = TITLE
        def self.pattern = PATTERN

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
