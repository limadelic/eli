require_relative '../../../config/utf8'
require_relative '../../../output/finding'
require_relative '../../../schema/template'

module Eli
  module Kinds
    module Claude
      module Agent
        class Front
          include Schema
          Utf8 = Config::Utf8
          Finding = Output::Finding
          HEAD = /\A---\n([\s\S]*?)\n---(?=\n|\z)/
          OPEN = /\A---\n\s*["']?[\w.-]+["']?[ \t]*:/
          FIELDS = %w[name description].freeze

          def self.path(kind)
            File.expand_path("../../../schema/templates/#{kind}.yml", __dir__)
          end

          def initialize(text, kind = 'agent', file = nil)
            @text = Utf8.of(text).delete_prefix("\uFEFF").gsub("\r\n", "\n")
            @kind = kind
            @file = file
          end

          def findings
            return [finding('frontmatter does not parse')] if doc.broken?
            return tagged if doc.tagged?
            return [finding('frontmatter has no closing "---"')] if open?

            sorted(fields + names)
          end

          def doc
            @doc ||= Doc.new(@text[HEAD, 1].to_s)
          end

          private

          def open?
            @text.match?(OPEN) && !@text.match?(HEAD)
          end

          def finding(text)
            Finding.new(1, nil, text)
          end

          def tagged
            doc.tags.map do |line, tag|
              text = "frontmatter has a tag #{tag}, eli takes no tags"
              Finding.new(line, nil, text)
            end
          end

          def limits
            @limits ||= Template.new(self.class.path(@kind), Shape)
          end

          def fields
            FIELDS.flat_map do |id|
              Field.new(doc, id, limits.value('frontmatter', id)).findings
            end
          end

          def names
            case @kind
            when 'agent' then Naming.new(doc).findings
            when 'skill' then SkillName.new(doc, @file).findings
            else []
            end
          end

          def sorted(findings)
            findings.sort_by.with_index do |finding, i|
              [finding.line, id(finding), i]
            end
          end

          def id(finding)
            finding.text.split(' ', 2).first
          end
        end
      end
    end
  end
end
