module Eli
  module Claude
    module Md
      class Loose
        KINDS = %i[para code quote html].freeze

        def initialize(node)
          @node = node
        end

        def kids(kinds = KINDS)
          lead = @node.children.first&.kind == :para
          rest = lead ? @node.children.drop(1) : @node.children
          rest.select { |kid| kinds.include?(kid.kind) }
        end

        def line(kid)
          @node.line + kid.line - 1
        end
      end
    end
  end
end
