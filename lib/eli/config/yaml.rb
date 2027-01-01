require 'psych'
require_relative 'broken'
require_relative 'scanner'

module Eli
  module Config
    module Yaml
      def self.load(text, **options)
        guard do
          check(Psych.parse(text))
          Psych.safe_load(text, **options)
        end
      end

      def self.parse(text)
        guard { Psych.parse(text) }
      end

      def self.dump(data)
        Psych.dump(blank(data)).delete_prefix("---\n")
      end

      def self.blank(value)
        return if value == {}

        value.is_a?(Hash) ? value.transform_values { |v| blank(v) } : value
      end

      def self.settings(text)
        guard do
          tree = Psych.parse(text)
          check(tree)
          revive(tree) if tree
        end
      end

      def self.scalar?(node)
        node.is_a?(Psych::Nodes::Scalar)
      end

      def self.mapping?(node)
        node.is_a?(Psych::Nodes::Mapping)
      end

      def self.alias?(node)
        node.is_a?(Psych::Nodes::Alias)
      end

      def self.list?(node)
        node.is_a?(Psych::Nodes::Sequence)
      end

      def self.guard
        yield
      rescue Psych::Exception => error
        raise Broken, error.message
      end

      def self.revive(tree)
        loader = Psych::ClassLoader::Restricted.new([], [])
        scanner = Psych::ScalarScanner.new(loader).extend(Scanner)
        Psych::Visitors::ToRuby.new(scanner, loader).accept(tree)
      end

      def self.tags(text)
        guard { tagged(Psych.parse(text)).map { |node| written(node.tag) } }
      end

      def self.tagged(node)
        return [] unless node.is_a?(Psych::Nodes::Node)

        own = node.respond_to?(:tag) && node.tag ? [node] : []
        own + Array(node.children).flat_map { |child| tagged(child) }
      end

      def self.written(tag)
        core = 'tag:yaml.org,2002:'
        tag.start_with?(core) ? "!!#{tag.delete_prefix(core)}" : tag
      end

      def self.check(node)
        return unless node.is_a?(Psych::Nodes::Node)

        names = keys(node)
        raise Psych::Exception, 'key written two times' if names.uniq != names

        Array(node.children).each { |child| check(child) }
      end

      def self.keys(node)
        return [] unless node.is_a?(Psych::Nodes::Mapping)

        node.children.each_slice(2).map(&:first)
          .grep(Psych::Nodes::Scalar).map(&:value)
      end
    end
  end
end
