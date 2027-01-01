module Eli
  module Cukes
    module Dsl
      class Key
        STRING = /\A"(.*)"\z/m
        FLAGGED = %r{\A/(.*)/([imx]*)\z}m
        WORD = %r{(?:\\.|\([^)]*\)|[^\s\\/()])+}m
        ALT = %r{#{WORD}(?:/#{WORD})+}m
        ALT_ALL = /\A#{ALT}\z/m
        TOKEN = %r{\\.|\{\w*\}|#{ALT}|\([^)]*\)|\s+|[^\s\\\{(]+|.}m
        PARAM = {
          'int' => '-?\d+',
          'float' => '-?\d+(?:\.\d+)?',
          'word' => '\S+',
          'string' => %q{(?:"[^"]*"|'[^']*')}
        }.freeze

        def initialize(key)
          @key = key
        end

        def regexp
          case @key
          when STRING then Regexp.new("\\A#{expression($1)}\\z")
          when FLAGGED then flagged($1, $2)
          else Regexp.new(@key)
          end
        end

        private

        def flagged(body, flags)
          flags.empty? ? Regexp.new(body) : Regexp.new(body, flags)
        end

        def expression(text)
          text.scan(TOKEN).map { |token| part(token) }.join
        end

        def part(token)
          case token
          when ALT_ALL then alternate(token)
          when /\A\{(\w*)\}\z/ then PARAM.fetch($1, '.+')
          else literal(token)
          end
        end

        def literal(token)
          case token
          when /\A\\(.)\z/m then Regexp.escape($1)
          when /\A\((.*)\)\z/m then "(?:#{Regexp.escape($1)})?"
          else Regexp.escape(token)
          end
        end

        def alternate(token)
          words = token.scan(WORD).map { |word| expression(word) }
          "(?:#{words.join('|')})"
        end
      end
    end
  end
end
