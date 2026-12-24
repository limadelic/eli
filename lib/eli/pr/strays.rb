module Eli
  class Pr
    class Strays
      ALLOWED = %w[main wip done]

      def initialize(names)
        @names = names
      end

      def lines
        return [] if bad.empty?

        ["pr/branches #{bad.join(', ')} is not #{list}"]
      end

      private

      def bad
        @names - ALLOWED
      end

      def list
        "#{ALLOWED[0...-1].join(', ')} or #{ALLOWED.last}"
      end
    end
  end
end
