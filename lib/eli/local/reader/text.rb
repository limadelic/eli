module Eli
  module Local
    module Reader
      def self.lines(...) = Text.lines(...)
      def self.squeeze(...) = Text.squeeze(...)
      def self.trim(...) = Text.trim(...)
      def self.spaces(...) = Text.spaces(...)
      def self.escape(...) = Text.escape(...)

      module Text
        SPACES = '\t\n\v\f\r \u00a0\u1680\u2000-\u200a' \
                 '\u2028\u2029\u202f\u205f\u3000\ufeff'
        SPACE = /[#{SPACES}]/
        ESCAPE = /\\([!-\/:-@\x5b-\x60{-~])/

        def self.spaces = SPACES
        def self.escape = ESCAPE

        def self.lines(text)
          Utf8.of(text).delete_prefix("\uFEFF")
            .gsub(/\r\n?/, "\n").split("\n", -1)
        end

        def self.indent(line)
          lead = line[/\A[ \t]*/]
          width = lead.each_char.reduce(0) { |col, char| tab(col, char) }
          (' ' * width) + line[lead.size..]
        end

        def self.tab(col, char)
          char == "\t" ? (col / 4 + 1) * 4 : col + 1
        end

        def self.squeeze(text)
          text.gsub(/#{SPACE}+/, ' ').delete_prefix(' ').delete_suffix(' ')
        end

        def self.trim(text)
          text.gsub(/\A#{SPACE}+|#{SPACE}+\z/, '')
        end

        def self.trim_end(text)
          text.sub(/#{SPACE}+\z/, '')
        end

        def self.join(lines)
          lines.map { |line| trim(line) }.join("\n")
        end

        def self.shown(line)
          trim_end(spaced(line.sub(/\A */, '')))
        end

        def self.row(line)
          spaced(line.sub(/\A */, '')).sub(/\A-\t/, '- ')
        end

        def self.spaced(line)
          line.gsub(/[\u2028\u2029]/, ' ')
        end
      end
    end
  end
end
