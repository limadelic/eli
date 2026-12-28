module Eli
  module Claude
    def self.hit(...) = Hit.new(...)

    class Hit
      attr_reader :file, :fault

      def initialize(file, fault)
        @file = file
        @fault = fault
      end

      def key(memo)
        [memo[file], fault.line, memo[fault.text]]
      end

      def labeled(label)
        Hit.new(label, fault)
      end

      def to_s
        "#{file}:#{fault.line} #{fault.text}"
      end
    end
  end
end
