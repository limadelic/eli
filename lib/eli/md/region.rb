module Eli
  module Md
    def self.region(...) = Region.new(...)

    class Region
      attr_reader :name, :line, :bullets

      def initialize(name, line = nil)
        @name = name
        @line = line
        @bullets = []
      end
    end
  end
end
