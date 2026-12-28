module Eli
  module Agent
    def self.front(...) = Front.new(...)

    class Front
      HEAD = /\A---\n([\s\S]*?)\n---(?=\n|\z)/
      OPEN = /\A---\n\s*["']?[\w.-]+["']?[ \t]*:/
      FIELDS = %w[name description].freeze

      def self.blank(text) = text.sub(HEAD) { |head| "\n" * head.count("\n") }

      def initialize(text, kind = 'agent', file = nil)
        @text = Utf8.of(text).delete_prefix("\uFEFF").gsub("\r\n", "\n")
        @kind = kind
        @file = file
      end

      def faults
        return [Fault.new(1, nil, 'frontmatter does not parse')] if doc.broken?
        return tagged if doc.tagged?
        return [Fault.new(1, nil, 'frontmatter has no closing "---"')] if open?

        sorted(fields + names)
      end

      def doc
        @doc ||= Doc.new(@text[HEAD, 1].to_s)
      end

      private

      def open?
        @text.match?(OPEN) && !@text.match?(HEAD)
      end

      def tagged
        doc.tags.map do |line, tag|
          text = "frontmatter has a tag #{tag}, eli takes no tags"
          Fault.new(line, nil, text)
        end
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
