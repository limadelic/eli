module RuboCop
  module Cop
    module Eli
      module Reach
        MESSAGE = 'no ::, %s is in reach: %s'

        def self.spec?(file)
          file.end_with?('_spec.rb')
        end

        def self.declared?(node)
          %i[class module].include?(node.parent&.type) &&
            node.parent.children.first.equal?(node)
        end

        def self.modules(node, file)
          return [] unless spec?(file)
          return [] if node.source.start_with?('::')

          ancestors = node.each_ancestor(:module)
          outer = ancestors.reject { |mod| mod.identifier.equal?(node) }
          outer.flat_map { |mod| mod.identifier.source.split('::') }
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
