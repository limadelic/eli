module Eli
  module Local
    class Lint
      def initialize(file)
        @file = file
      end

      def hits
        Scan.new(Utf8.read(@file), file: @file).hits.map do |hit|
          fault = Fault.new(hit.line, nil, "#{hit.id} #{hit.text}")
          Claude::Hit.new(@file, fault)
        end
      end
    end
  end
end
