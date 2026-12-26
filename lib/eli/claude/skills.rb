module Eli
  module Claude
    class Skills
      LIMITS = %w[sections steps step bullet].freeze

      def initialize(stack, home)
        @stack = stack
        @home = home
        @templates = {}
      end

      def hits(file)
        text = Utf8.read(file)
        front = Agent::Front.new(text, Kind.of(file).to_s, file)
        found = front.faults + links(text, file) + body(text) +
          refs(front, file)
        found.map { |fault| Hit.new(file, fault) }
      end

      private

      def refs(front, file)
        return [] unless Kind.of(file) == :agent

        Agent::Refs.new(front.doc, file, @home).faults
      end

      def body(text)
        Agent::Body.new(text).faults(limits)
      end

      def limits
        cfg = config
        @templates[cfg] ||= Template.new('skill', Agent::Shape, cfg)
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
