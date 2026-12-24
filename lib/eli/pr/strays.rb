module Eli
  class Pr
    class Strays
      ALLOWED = %w[main wip done]

      def initialize(names, extra)
        @names = names
        @extra = extra
      end

      def lines
        return [] if bad.empty?

        ["pr/branches #{bad.join(', ')} is not #{list}"]
      end

      private

      def bad
        @names - allowed
      end

      def allowed
        ALLOWED + @extra
      end

      def list
        "#{allowed[0...-1].join(', ')} or #{allowed.last}"
      end
    end
  end
end
