module RuboCop
  module Cop
    module Eli
      module TestUse
        TESTS = %w[is_a? kind_of? instance_of?].freeze

        def self.test?(node)
          case node.parent&.type
          when :send then TESTS.include?(node.parent.method_name.to_s)
          when :when then !node.equal?(node.parent.children.last)
          when :array then rescued?(node.parent)
          end
        end

        def self.rescued?(list)
          resbody = list.parent
          resbody&.resbody_type? && list.equal?(resbody.children.first)
        end
      end
    end
  end
end
