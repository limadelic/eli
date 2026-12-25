module Eli
  module Claude
    class Lint
      ITEM = /\A( *)(\d+[.)]|[-*+])\s+\S/

      def initialize(file, template)
        @file = file
        @template = template
      end

      def lines
        sorted(faults).map { |fault| "#{@file}:#{fault.line} #{fault.text}" }
      end

      private

      def document
        @document ||= Document.new(Utf8.read(@file), folder, front: false)
      end

      def folder
        File.dirname(@file)
      end

      def sorted(faults)
        faults.sort_by.with_index { |fault, i| [fault.line, i] }
      end

      def faults
        bullets + links + size
      end

      def links
        Checks::Links.new(document, nil, 'does not exist').faults
      end

      def bullets
        rows = document.visible.each_with_index
        rows.filter_map { |row, index| bullet(row, index + 1) }
      end

      def bullet(row, line)
        mark = top_mark(row)
        Fault.new(line, nil, "bullet #{mark} > #{want}") if bad?(mark)
      end

      def want
        @template.value('bullets', 'mark')
      end

      def bad?(mark)
        !mark.nil? && mark != want
      end

      def top_mark(row)
        match = ITEM.match(row)
        match[2] if match && match[1].empty?
      end

      def size
        limit = @template.value('size')
        return [] unless document.size > limit

        [Fault.new(limit + 1, nil, "size #{document.size} > #{limit}")]
      end
    end
  end
end
