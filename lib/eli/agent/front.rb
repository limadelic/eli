module Eli
  module Agent
    class Front
      HEAD = /\A---\n([\s\S]*?)\n---(?=\n|\z)/
      FIELDS = %w[name description].freeze

      def initialize(text, kind = 'agent', file = nil)
        @text = Utf8.of(text).delete_prefix("\uFEFF").gsub("\r\n", "\n")
        @kind = kind
        @file = file
      end

      def faults
        return [Fault.new(1, nil, 'frontmatter does not parse')] if doc.broken?

        sorted(fields + names)
      end

      private

      def doc
        @doc ||= Doc.new(@text[HEAD, 1].to_s)
      end

      def limits
        @limits ||= Template.new(@kind, Shape)
      end

      def fields
        FIELDS.flat_map do |id|
          Field.new(doc, id, limits.value('frontmatter', id)).faults
        end
      end

      def names
        case @kind
        when 'agent' then Naming.new(doc).faults
        when 'skill' then SkillName.new(doc, @file).faults
        else []
        end
      end

      def sorted(faults)
        faults.sort_by.with_index { |fault, i| [fault.line, id(fault), i] }
      end

      def id(fault)
        fault.text.split(' ', 2).first
      end
    end
  end
end
