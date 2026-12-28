require_relative 'port'
require_relative 'reach'

module RuboCop
  module Cop
    module Eli
      class Colons < RuboCop::Cop::Base
        MESSAGE = 'no ::, %s'
        INCLUDE = 'no ::, include %s or alias it at the top: %s = %s'
        ALIAS = 'no ::, alias it at the top: %s = %s'
        PATH = /\A[A-Z]\w*(::[A-Z]\w*)+\z/

        def on_const(node)
          return unless node.source.include?('::')
          return if free?(node)

          add_offense(node, message: reason(node.source, modules(node)))
        end

        def on_casgn(node)
          scope, name = node.children
          return unless scope&.const_type?

          path = "#{scope.source}::#{name}"
          return if outside?(path)

          add_offense(node, message: reason(path))
        end

        private

        def reason(path, mods = [])
          return format(MESSAGE, path) unless own?(path)
          return Reach.message(path, mods) if inside?(path, mods)

          parts = names(path)
          return format(ALIAS, parts.last, parts.join('::')) if parts.size > 2

          format(INCLUDE, parts.first, parts.last, parts.join('::'))
        end

        def free?(node)
          scope?(node) || outside?(node.source) || aliased?(node) ||
            self_scope?(node) || reached?(node)
        end

        def reached?(node)
          Reach.spec?(processed_source.file_path) && own?(node.source) &&
            !node.source.start_with?('::') && !Reach.declared?(node) &&
            !inside?(node.source, modules(node))
        end

        def inside?(path, mods)
          mods.include?(names(path).first)
        end

        def modules(node)
          Reach.modules(node, processed_source.file_path)
        end

        def self_scope?(node)
          %w[self self.class].include?(node.children.first&.source)
        end

        def scope?(node)
          parent = node.parent
          return false unless parent&.const_type? || parent&.casgn_type?

          parent.children.first.equal?(node)
        end

        def aliased?(node)
          line = node.parent
          line&.casgn_type? && line.children[2].equal?(node) &&
            alias_line?(line) && top?(line) && !outer?(node.source)
        end

        def alias_line?(line)
          return false unless line.casgn_type? && line.single_line?

          scope, _name, value = line.children
          scope.nil? && value&.const_type? && PATH.match?(value.source)
        end

        def top?(line)
          scope = scope_of(line)
          return false unless class_body?(scope)

          before(scope, line).all? { |item| top_line?(item) }
        end

        def scope_of(line)
          parent = line.parent
          parent&.begin_type? ? parent : line
        end

        def class_body?(scope)
          owner = scope.parent
          %i[class module].include?(owner&.type) &&
            owner.children.last.equal?(scope)
        end

        def before(scope, line)
          items = scope.begin_type? ? scope.children : [scope]
          items.take_while { |item| !item.equal?(line) }
        end

        def top_line?(line)
          alias_line?(line) || include_line?(line)
        end

        def include_line?(line)
          line.send_type? && line.receiver.nil? &&
            %i[include extend].include?(line.method_name)
        end

        def names(path)
          path.delete_prefix('::').split('::')
        end

        def outer?(path)
          Array(cop_config['Outside']).include?(names(path).first)
        end

        def own?(path)
          !outer?(path) && names(path).first.match?(/\A[A-Z]/)
        end

        def outside?(path)
          outer?(path) && adapter?
        end

        def adapter?
          globs = Hash(config.for_cop('Eli/Port')['Adapters']).values.flatten
          Port.adapter?(config, processed_source.file_path, globs)
        end
      end
    end
  end
end
