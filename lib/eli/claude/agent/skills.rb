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
        Document = Md::Document
        Links = Md::Limits::Links
        Template = Config::Template
        LIMITS = %w[sections steps step bullet].freeze
        AGENT = File.expand_path('agent.yml', __dir__)
        SKILL = File.expand_path('../skill/skill.yml', __dir__)

        def initialize(stack, home)
          @stack = stack
          @home = home
        end

        def findings(file, path)
          text = Utf8.read(path)
          front = Front.new(text, frontmatter(file), names(file, path))
          found = front.findings + links(text, path) + body(text) +
            refs(file, front, path)
          found.map { |finding| finding.at(path) }
        end

        private

        def frontmatter(file)
          Template.new(file == :agent ? AGENT : SKILL, Shape)
        end

        def names(file, path)
          return ->(doc) { Naming.new(doc).findings } if file == :agent

          ->(doc) { SkillName.new(doc, path).findings }
        end

        def refs(file, front, path)
          return [] unless file == :agent

          Refs.new(front.doc, path, @home).findings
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
