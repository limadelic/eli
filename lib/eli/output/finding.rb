module Eli
  module Output
    class Finding
      attr_reader :file, :line, :region, :text

      def initialize(line, region, text, file = nil)
        @file = file
        @line = line
        @region = region
        @text = text
      end

      def at(file)
        Finding.new(line, region, text, file)
      end

      def key(memo)
        [memo[file], line, memo[text]]
      end

      def to_s
        "#{file}:#{line} #{text}"
      end
    end
  end
end
