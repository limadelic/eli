module Eli
  module Schema
    class Fault
      attr_reader :line, :region, :text

      def initialize(line, region, text)
        @line = line
        @region = region
        @text = text
      end
    end
  end
end
