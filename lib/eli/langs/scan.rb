require_relative '../config/disk'
require_relative '../config/utf8'
require_relative 'tongue'

module Eli
  module Langs
    class Scan
      include Config

      def initialize(base, file, name = file)
        @base = base
        @file = file
        @name = name
      end

      def findings
        bytes = bytes_of
        return [] if skip?(bytes)

        marks(Utf8.of(bytes).lines).each_with_index.filter_map do |found, i|
          "#{@name}:#{i + 1} #{found}, write it in ruby" if found
        end
      end

      private

      def skip?(bytes)
        bytes.nil? || (bytes.include?("\0") && Tongue.of_file(@file).nil?)
      end

      def bytes_of
        local = Disk.join(@base, @file)
        Disk.file?(local) && !Disk.symlink?(local) ? Disk.bytes(local) : nil
      end

      def marks(lines)
        found = lines.map { |line| Tongue.of_line(line) }
        found = [nil] if found.empty?
        found[0] ||= Tongue.of_file(@file)
        found
      end
    end
  end
end
