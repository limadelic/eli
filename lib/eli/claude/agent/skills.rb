require_relative '../skill/shape'
require_relative '../md/document'
require_relative '../../config/utf8'
require_relative '../md/limits/links'
require_relative '../../config/template'
require_relative '../skill/front'
require_relative '../skill/skill_name'
require_relative '../skill/refs'
require_relative '../skill/body'
require_relative 'naming'

module Eli
  module Claude
    module Agent
      class Skills
        Utf8 = Config::Utf8
        include Skill
        Document = Eli::Claude::Md::Document
        Links = Eli::Claude::Md::Limits::Links
        Template = Config::Template
        LIMITS = %w[sections steps step bullet].freeze
        AGENT = File.expand_path('agent.yml', __dir__)
        SKILL = File.expand_path('../skill/skill.yml', __dir__)

        def initialize(stack, home)
          @stack = stack
          @home = home
        end

        def findings(kind, file)
          text = Utf8.read(file)
          front = Front.new(text, frontmatter(kind), names(kind, file))
          found = front.findings + links(text, file) + body(text) +
            refs(kind, front, file)
          found.map { |finding| finding.at(file) }
        end

        private

        def frontmatter(kind)
          Template.new(kind == :agent ? AGENT : SKILL, Shape)
        end

        def names(kind, file)
          return ->(doc) { Naming.new(doc).findings } if kind == :agent

          ->(doc) { SkillName.new(doc, file).findings }
        end

        def refs(kind, front, file)
          return [] unless kind == :agent

          Refs.new(front.doc, file, @home).findings
        end

        def body(text)
          Body.new(text).findings(limits)
        end

        def limits
          Template.new(SKILL, Shape, config)
        end

        def config
          @stack.merged.slice(*LIMITS)
        end

        def links(text, file)
          doc = Document.new(text, File.dirname(file))
          Links.new(doc, nil, 'does not exist').findings
        end
      end
    end
  end
end
