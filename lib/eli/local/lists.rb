require_relative 'checks/lists'

module Eli
  module Local
    module Lists
      def self.known?(name)
        !Checks.list(name).nil?
      end

      def self.rules(name, rules = Rules.new)
        Checks.list(name).map { |check| check.rule(rules) }
      end
    end
  end
end
