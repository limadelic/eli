module Eli
  module Claude
    class Hit
      attr_reader :file, :fault

      def initialize(file, fault)
        @file = file
        @fault = fault
      end

      def key
        [Local::Order.key(file), fault.line, Local::Order.key(fault.text)]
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
