module RuboCop
  module Cop
    module Eli
      module Reach
        MESSAGE = 'no ::, %s is in reach: %s'

        def self.modules(node, file)
          return [] unless file.end_with?('_spec.rb')
          return [] if node.source.start_with?('::')

          node.each_ancestor(:module).map { |mod| mod.identifier.source }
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
