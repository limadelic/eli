module Eli
  module Claude
    class Hit
      attr_reader :file, :fault

      def initialize(file, fault)
        @file = file
        @fault = fault
      end

      def key
        [Local::Order.key(file), fault.line, Local::Order.key(id)]
      end

      def to_s
        "#{file}:#{fault.line} #{fault.text}"
      end

      private

      def id
        fault.text.split(' ', 2).first
      end
    end
  end
end
