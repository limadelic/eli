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
        return [] if unreadable?

        bytes = bytes_of
        return [] if skip?(bytes)

        marked(bytes)
      end

      def note
        Disk.unread(@name, local) if unreadable?
      end

      def unreadable?
        return true if Disk.lost?(local)

        regular? && !Disk.readable?(local)
      end

      private

      def regular?
        Disk.file?(local) && !Disk.symlink?(local)
      end

      def marked(bytes)
        marks(Utf8.of(bytes).lines).each_with_index.filter_map do |found, i|
          "#{@name}:#{i + 1} #{found}, write it in ruby" if found
        end
      end

      def skip?(bytes)
        bytes.nil? || (bytes.include?("\0") && Tongue.of_file(@file).nil?)
      end

      def bytes_of
        regular? ? Disk.bytes(local) : nil
      end

      def local = Disk.join(@base, @file)

      def marks(lines)
        found = lines.each_with_index.map { |line, i| mark(line, i) }
        found[0] ||= Tongue.of_file(@file)
        found
      end

      def mark(line, index)
        Tongue.of_line(line) unless Tongue.comment?(line, index)
      end
    end
  end
end
