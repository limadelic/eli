require_relative '../checks'

module Eli
  module Local
    module Checks
      def self.list(...) = Lists.list(...)

      module Lists
        def self.list(name) = LISTS[name]
      end
    end
  end
end
