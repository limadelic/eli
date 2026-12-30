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
          !superclass?(node) && spec?(file) && !declared?(node)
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

          words = outer_words(node)
          (1..words.size).map { |size| words.take(size).join('::') }
        end

        def self.outer_words(node)
          outer = node.each_ancestor(:module).reject do |mod|
            mod.identifier.equal?(node)
          end
          outer.reverse.flat_map { |mod| mod.identifier.source.split('::') }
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

        def self.short(path, mods)
          full = expand(path.delete_prefix('::').split('::'), mods)
          return unless full

          cuts = (full.size - 1).downto(1).map { |size| cut(full, size, mods) }
          best = cuts.compact.first
          best unless best == path.delete_prefix('::')
        end

        def self.expand(parts, mods)
          mod = deepest(parts.first, mods)
          mod && mod.split('::') + parts.drop(1)
        end

        def self.deepest(word, mods)
          named = mods.select { |mod| mod.split('::').last == word }
          named.max_by { |mod| mod.split('::').size }
        end

        def self.cut(full, size, mods)
          head, rest = full.take(size), full.drop(size)
          name = head.join('::')
          return unless mods.include?(name) && fits?(name, rest.first, mods)

          rest.join('::')
        end

        def self.fits?(head, word, mods)
          found = deepest(word, mods)
          found.nil? || found.split('::').size <= head.split('::').size + 1
        end

        def self.message(path, mods)
          rest = short(path, mods)
          format(MESSAGE, path, rest) if rest
        end
      end
    end
  end
end
