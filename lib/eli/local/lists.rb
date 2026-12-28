require_relative 'checks/lists'

module Eli
  module Local
    def self.known?(name) = Lists.known?(name)

    def self.rules(...) = Lists.rules(...)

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
