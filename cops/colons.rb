require_relative 'port/port'
require_relative 'reach'

module RuboCop
  module Cop
    module Eli
      class Colons < RuboCop::Cop::Base
        MESSAGE = 'no ::, %s'
        INCLUDE = 'no ::, include %s or alias it at the top: %s = %s'
        ALIAS = 'no ::, alias it at the top: %s = %s'
        ROOT = 'no ::, write %s'
        RENAME = 'no ::, rename %s, then %s'
        INCLUDE_TOP = 'include %s or alias it at the top'
        ALIAS_TOP = 'alias it at the top'

        def on_const(node)
          return unless node.source.include?('::')
          return if free?(node)

          add_offense(node, message: why(node))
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

          fix(names(path))
        end

        def fix(parts)
          return format(ROOT, parts.first) if parts.size == 1
          return format(ALIAS, parts.last, parts.join('::')) if parts.size > 2

          format(INCLUDE, parts.first, parts.last, parts.join('::'))
        end

        def why(node)
          return renamed(node) if named?(node)

          reason(node.source, modules(node))
        end

        def renamed(node)
          parts = names(node.source)
          how = parts.size > 2 ? ALIAS_TOP : format(INCLUDE_TOP, parts.first)
          format(RENAME, parts.last, how)
        end

        def free?(node)
          scope?(node) || outside?(node.source) || aliased?(node) ||
            self_scope?(node) || reached?(node) || mixin?(node)
        end

        def named?(node)
          Reach.superclass?(node) && ours?(node) &&
            !inside?(node.source, modules(node)) &&
            tail(node.source) == tail(node.parent.children.first.source)
        end

        def ours?(node)
          own?(node.source) && !node.source.start_with?('::')
        end

        def tail(path)
          names(path).last
        end

        def mixin?(node)
          ours?(node) && Reach.mixin?(node)
        end

        def reached?(node)
          ours?(node) && !inside?(node.source, modules(node)) &&
            (Reach.open?(node, processed_source.file_path) || Reach.bare?(node))
        end

        def inside?(path, mods)
          !Reach.short(path, mods).nil?
        end

        def modules(node)
          Reach.modules(node, processed_source.file_path)
        end

        def self_scope?(node)
          %w[self self.class].include?(node.children.first&.source) ||
            Reach.described?(node, processed_source.file_path)
        end

        def scope?(node)
          parent = node.parent
          return false unless parent&.const_type? || parent&.casgn_type?

          parent.children.first.equal?(node)
        end

        def aliased?(node)
          line = node.parent
          line&.casgn_type? && line.children[2].equal?(node) &&
            Reach.alias_line?(line) && Reach.top?(line) &&
            !outer?(node.source)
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
          adapters = Hash(config.for_cop('Eli/Port')['Adapters']).values
          adapters.any? do |files|
            Adapters.adapter?(config, processed_source.file_path, files)
          end
        end
      end
    end
  end
end
