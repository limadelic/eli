module Eli
  module Local
    module Text
      SPACE = /[[:space:]\ufeff]/

      def self.lines(text)
        text.delete_prefix("\uFEFF").gsub(/\r\n?/, "\n").split("\n", -1)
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
