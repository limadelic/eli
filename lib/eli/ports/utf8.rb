require 'uri'
require_relative 'disk'
require_relative '../wide'

module Eli
  module Ports
    module Utf8
      CONTROL = /[\x00-\x08\x0b-\x1f\x7f]/
      MARKS = ["\xFF\xFE".b, "\xFE\xFF".b].freeze

      def self.of(text)
        text.dup.force_encoding(Encoding::UTF_8).scrub
      end

      def self.unescape(text)
        URI::DEFAULT_PARSER.unescape(text)
      end

      def self.show(text)
        text.gsub(CONTROL) do |char|
          char == "\0" ? '\0' : format('\x%02x', char.ord)
        end
      end

      def self.read(path, disk = Disk)
        bytes = disk.bytes(path)
        raise Wide, "#{path} is not UTF-8" if wide?(bytes)

        of(bytes)
      end

      def self.wide?(bytes)
        MARKS.any? { |mark| bytes.start_with?(mark) }
      end
    end
  end
end
