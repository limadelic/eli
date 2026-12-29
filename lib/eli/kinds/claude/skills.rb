require_relative '../../ports/utf8'
require_relative '../../schema/checks'
require_relative '../../schema/template'
require_relative '../../output/hit'

module Eli
  module Kinds
    module Claude
      class Skills
        Utf8 = Ports::Utf8
        include Agent
        include Schema
        Document = Md::Document
        Links = Schema::Checks::Links
        Hit = Output::Hit
        AgentShape = Agent::Shape
        LIMITS = %w[sections steps step bullet].freeze

        def initialize(stack, home)
          @stack = stack
          @home = home
        end

        def hits(kind, file)
          text = Utf8.read(file)
          front = Front.new(text, kind.to_s, file)
          found = front.faults + links(text, file) + body(text) +
            refs(kind, front, file)
          found.map { |fault| Hit.new(file, fault) }
        end

        private

        def refs(kind, front, file)
          return [] unless kind == :agent

          Refs.new(front.doc, file, @home).faults
        end

        def body(text)
          Body.new(text).faults(limits)
        end

        def limits
          Template.new('skill', AgentShape, config)
        end

        def config
          @stack.merged.slice(*LIMITS)
        end

        def links(text, file)
          doc = Document.new(text, File.dirname(file))
          Links.new(doc, nil, 'does not exist').faults
        end
      end
    end
  end
end
