require_relative '../output/error'

module Eli
  module Config
    include Output
    class Broken < Error
      attr_reader :line

      def initialize(message = nil, line = nil)
        super(message)
        @line = line
      end
    end
  end
end
