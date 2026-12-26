module Eli
  module Claude
    class Skills
      LIMITS = %w[sections steps step bullet].freeze

      def initialize(stack)
        @stack = stack
      end

      def hits(file)
        text = Utf8.read(file)
        found = Agent::Front.new(text, Kind.of(file).to_s, file).faults +
          links(text, file) + body(text)
        found.map { |fault| Hit.new(file, fault) }
      end

      private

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
