module Eli
  module Config
    module Utf8
      MARKS = ["\xFF\xFE".b, "\xFE\xFF".b].freeze

      def self.of(text)
        text.dup.force_encoding('UTF-8').scrub
      end

      def self.unescape(text)
        enc = text.encoding.name == 'US-ASCII' ? 'UTF-8' : text.encoding
        bytes = text.b.gsub(/%\h\h/) { |escape| escape[1, 2].hex.chr }
        bytes.force_encoding(enc)
      end

      def self.wide?(bytes)
        MARKS.any? { |mark| bytes.start_with?(mark) }
      end
    end
  end
end
