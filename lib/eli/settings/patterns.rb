module Eli
  module Settings
    module Patterns
      KINDS = %w[agent claude local skill].freeze
      WORDS = %w[global help local pr rules skill].freeze
      HINT = 'use agent, claude, local or skill'.freeze

      def self.faults(block, entry = PatternEntry)
        return [] if block.nil?
        return ['patterns: is not a map'] unless block.is_a?(Hash)

        block.flat_map { |name, value| entry.new(name, value).faults }
      end
    end
  end
end
