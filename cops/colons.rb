require_relative 'port'

module RuboCop
  module Cop
    module Eli
      class Colons < RuboCop::Cop::Base
        MESSAGE = 'no ::, %s'

        def on_const(node)
          return unless node.source.include?('::')
          return if scope?(node) || outside?(node.source)

          add_offense(node, message: format(MESSAGE, node.source))
        end

        def on_casgn(node)
          scope, name = node.children
          return unless scope&.const_type?

          path = "#{scope.source}::#{name}"
          return if outside?(path)

          add_offense(node, message: format(MESSAGE, path))
        end

        private

        def scope?(node)
          parent = node.parent
          return false unless parent&.const_type? || parent&.casgn_type?

          parent.children.first.equal?(node)
        end

        def outside?(path)
          name = path.delete_prefix('::').split('::').first
          Array(cop_config['Outside']).include?(name) && adapter?
        end

        def adapter?
          globs = Hash(config.for_cop('Eli/Port')['Adapters']).values.flatten
          Port.adapter?(config, processed_source.file_path, globs)
        end
      end
    end
  end
end
