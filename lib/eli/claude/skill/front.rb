require_relative '../../config/utf8'
require_relative '../../output/finding'
require_relative 'doc'
require_relative 'field'

module Eli
  module Claude
    module Skill
      class Front
        Utf8 = Config::Utf8
        Finding = Output::Finding
        HEAD = /\A---\n([\s\S]*?)\n---(?=\n|\z)/
        OPEN = /\A---\n\s*["']?[\w.-]+["']?[ \t]*:/
        FIELDS = %w[name description].freeze

        def initialize(text, template, names)
          @text = Utf8.of(text).delete_prefix("\uFEFF").gsub("\r\n", "\n")
          @template = template
          @names = names
        end

        def findings
          return [broken] if doc.broken?
          return tagged if doc.tagged?
          return [finding('frontmatter has no closing "---"')] if open?

          sorted(fields + @names.call(doc))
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

        def broken
          fault = doc.broken
          line = fault.line ? fault.line + 1 : 1
          Finding.new(line, nil, "frontmatter does not parse: #{fault.message}")
        end

        def tagged
          doc.tags.map do |line, tag|
            text = "frontmatter has a tag #{tag}, eli takes no tags"
            Finding.new(line, nil, text)
          end
        end

        def fields
          FIELDS.flat_map do |id|
            Field.new(doc, id, @template.value('frontmatter', id)).findings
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
