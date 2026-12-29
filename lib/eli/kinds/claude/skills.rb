require_relative 'agent/shape'
require_relative '../../claude/md/document'
require_relative '../../config/utf8'
require_relative '../../schema/checks'
require_relative '../../schema/template'

module Eli
  module Kinds
    module Claude
      class Skills
        Utf8 = Config::Utf8
        include Agent
        include Schema
        Document = Eli::Claude::Md::Document
        Links = Schema::Checks::Links
        AgentShape = Agent::Shape
        LIMITS = %w[sections steps step bullet].freeze
        AGENT = File.expand_path('../../schema/templates/agent.yml', __dir__)
        PATH = File.expand_path('../../schema/templates/skill.yml', __dir__)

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
          Template.new(kind == :agent ? AGENT : PATH, AgentShape)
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
          Template.new(PATH, AgentShape, config)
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
