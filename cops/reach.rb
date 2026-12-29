module RuboCop
  module Cop
    module Eli
      module Reach
        MESSAGE = 'no ::, %s is in reach: %s'
        PATH = /\A[A-Z]\w*(::[A-Z]\w*)+\z/

        def self.spec?(file)
          file.end_with?('_spec.rb')
        end

        def self.declared?(node)
          %i[class module].include?(node.parent&.type) &&
            node.parent.children.first.equal?(node)
        end

        def self.superclass?(node)
          parent = node.parent
          parent&.class_type? && parent.children[1].equal?(node)
        end

        def self.open?(node, file)
          superclass?(node) || spec?(file) && !declared?(node)
        end

        def self.described?(node, file)
          node.children.first&.source == 'described_class' && spec?(file)
        end

        def self.bare?(node)
          node.each_ancestor(:module, :class).none?
        end

        def self.modules(node, file)
          return [] unless spec?(file)
          return [] if node.source.start_with?('::')

          ancestors = node.each_ancestor(:module)
          outer = ancestors.reject { |mod| mod.identifier.equal?(node) }
          outer.flat_map { |mod| mod.identifier.source.split('::') }
        end

        def self.mixin?(node)
          line = node.parent
          line&.send_type? && line.receiver.nil? &&
            %i[include extend].include?(line.method_name) && top?(line)
        end

        def self.alias_line?(line)
          return false unless line.casgn_type? && line.single_line?

          scope, _name, value = line.children
          scope.nil? && value&.const_type? && PATH.match?(value.source)
        end

        def self.top?(line)
          scope = scope_of(line)
          return false unless class_body?(scope)

          before(scope, line).all? { |item| top_line?(item) }
        end

        def self.scope_of(line)
          parent = line.parent
          parent&.begin_type? ? parent : line
        end

        def self.class_body?(scope)
          owner = scope.parent
          %i[class module].include?(owner&.type) &&
            owner.children.last.equal?(scope)
        end

        def self.before(scope, line)
          items = scope.begin_type? ? scope.children : [scope]
          items.take_while { |item| !item.equal?(line) }
        end

        def self.top_line?(line)
          alias_line?(line) || call_line?(line)
        end

        def self.call_line?(line)
          line.send_type? && line.receiver.nil? &&
            %i[include extend module_function].include?(line.method_name)
        end

        def self.message(path, mods)
          parts = path.delete_prefix('::').split('::')
          parts.shift while parts.size > 1 && mods.include?(parts.first)
          format(MESSAGE, path, parts.join('::'))
        end
      end
    end
  end
end
