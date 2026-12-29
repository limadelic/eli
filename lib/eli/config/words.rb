require_relative 'word'

module Eli
  module Config
    module Words
      def self.faults(block, entry = Word)
        return [] if block.nil?
        return ['patterns: is not a map'] unless block.is_a?(Hash)

        block.flat_map { |name, value| entry.new(name, value).faults }
      end
    end
  end
end
