module Eli
  module Kinds
    class Pr
      class Branches
        def initialize(names, extra, rules = Rules.new)
          @names = names
          @extra = extra
          @rules = rules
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
          @rules.branches + @extra
        end

        def list
          "#{allowed[0...-1].join(', ')} or #{allowed.last}"
        end
      end
    end
  end
end
