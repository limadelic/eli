module Eli
  module Claude
    class Lint
      def initialize(file, template)
        @file = file
        @template = template
      end

      def lines
        hits.map(&:to_s)
      end

      def hits
        return [] unless File.readable?(@file)

        sorted(faults).map { |fault| Hit.new(@file, fault) }
      end

      private

      def scan
        @scan ||= Scan.new(text, File.dirname(@file))
      end

      def text
        @text ||= Utf8.read(@file)
      end

      def sorted(faults)
        faults.sort_by.with_index { |fault, i| [fault.line, i] }
      end

      def faults
        bullets + links + size
      end

      def links
        Checks::Links.new(scan, nil, 'does not exist').faults
      end

      def bullets
        scan.items.reject { |item| item.mark == want }.map do |item|
          Fault.new(item.line, nil, "bullet #{item.mark} > #{want}")
        end
      end

      def want
        @template.value('bullets', 'mark')
      end

      def size
        limit = @template.value('size')
        count = Md::Document.new(text).size
        return [] unless count > limit

        [Fault.new(limit + 1, nil, "size #{count} > #{limit}")]
      end
    end
  end
end
