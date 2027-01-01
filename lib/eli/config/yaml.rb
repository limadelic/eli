require 'psych'
require_relative 'broken'
require_relative 'scanner'

module Eli
  module Config
    module Yaml
      def self.load(text, **options)
        guard(text) do
          check(Psych.parse(text))
          Psych.safe_load(text, **options)
        end
      end

      def self.parse(text)
        guard(text) { Psych.parse(text) }
      end

      def self.dump(data)
        Psych.dump(blank(data)).delete_prefix("---\n")
      end

      def self.blank(value)
        return if value == {}

        value.is_a?(Hash) ? value.transform_values { |v| blank(v) } : value
      end

      def self.settings(text)
        guard(text) do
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

      def self.guard(text)
        yield
      rescue Psych::SyntaxError => error
        raise Broken.new(error.problem, line(text, error))
      rescue Psych::Exception => error
        raise Broken, error.message
      end

      Trail = Class.new(Psych::Handler) do
        attr_reader :line

        def initialize
          @parser = Psych::Parser.new(self)
        end

        def run(text)
          @parser.parse(text)
        rescue Psych::SyntaxError
          @line
        end

        def scalar(*)
          @line = @parser.mark.line + 1
        end
      end

      def self.line(text, error)
        block = error.context == 'while parsing a block mapping'
        block ? Trail.new.run(text) : [error.line, text.lines.size].min
      end

      def self.revive(tree)
        loader = Psych::ClassLoader::Restricted.new([], [])
        scanner = Psych::ScalarScanner.new(loader).extend(Scanner)
        Psych::Visitors::ToRuby.new(scanner, loader).accept(tree)
      end

      def self.tags(text)
        guard(text) do
          tagged(Psych.parse(text)).map { |node| written(node.tag) }
        end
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
        raise Psych::Exception, 'key written two times' if repeat(node)
      end

      def self.repeat(node)
        return unless node.is_a?(Psych::Nodes::Node)

        twice(keys(node)) || inside(node)
      end

      def self.twice(keys)
        values = keys.map(&:value)
        keys.find.with_index { |key, i| values.first(i).include?(key.value) }
      end

      def self.inside(node)
        Array(node.children).filter_map { |child| repeat(child) }.first
      end

      def self.keys(node)
        return [] unless node.is_a?(Psych::Nodes::Mapping)

        node.children.each_slice(2).map(&:first).grep(Psych::Nodes::Scalar)
      end
    end
  end
end
