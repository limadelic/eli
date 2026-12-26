require 'psych'
require_relative 'settings/scanner'

module Eli
  module Yaml
    def self.load(text, **options)
      check(Psych.parse(text))
      Psych.safe_load(text, **options)
    end

    def self.settings(text)
      tree = Psych.parse(text)
      check(tree)
      revive(tree) if tree
    end

    def self.revive(tree)
      loader = Psych::ClassLoader::Restricted.new([], [])
      scanner = Settings::Scanner.new(loader)
      Psych::Visitors::ToRuby.new(scanner, loader).accept(tree)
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
