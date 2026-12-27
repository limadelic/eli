module Eli
  module Claude
    class Skills
      LIMITS = %w[sections steps step bullet].freeze

      def initialize(stack, home)
        @stack = stack
        @home = home
      end

      def hits(kind, file)
        text = Utf8.read(file)
        front = Agent::Front.new(text, kind.to_s, file)
        found = front.faults + links(text, file) + body(text) +
          refs(kind, front, file)
        found.map { |fault| Hit.new(file, fault) }
      end

      private

      def refs(kind, front, file)
        return [] unless kind == :agent

        Agent::Refs.new(front.doc, file, @home).faults
      end

      def body(text)
        Agent::Body.new(text).faults(limits)
      end

      def limits
        Template.new('skill', Agent::Shape, config)
      end

      def config
        @stack.merged.slice(*LIMITS)
      end

      def links(text, file)
        doc = Md::Document.new(text, File.dirname(file))
        Checks::Links.new(doc, nil, 'does not exist').faults
      end
    end
  end
end
