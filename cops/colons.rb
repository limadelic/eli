require_relative 'port'

module RuboCop
  module Cop
    module Eli
      class Colons < RuboCop::Cop::Base
        MESSAGE = 'no ::, %s'

        def on_const(node)
          return unless node.source.include?('::')
          return if scope?(node) || outside?(node)

          add_offense(node, message: format(MESSAGE, node.source))
        end

        def on_casgn(node)
          scope, name = node.children
          return unless scope&.const_type?

          path = "#{scope.source}::#{name}"
          add_offense(node, message: format(MESSAGE, path))
        end

        private

        def scope?(node)
          node.parent&.const_type? && node.parent.children.first.equal?(node)
        end

        def outside?(node)
          name = node.source.delete_prefix('::').split('::').first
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
