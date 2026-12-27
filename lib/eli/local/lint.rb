module Eli
  module Local
    class Lint
      KINDS = { fork: 'fork', plan: 'plan' }.freeze

      def initialize(file, kind = nil)
        @file = file
        @kind = KINDS[kind]
      end

      def hits
        Scan.new(Utf8.read(@file), file: @file, kind: @kind).hits.map do |hit|
          fault = Fault.new(hit.line, nil, "#{hit.id} #{hit.text}")
          Claude::Hit.new(@file, fault)
        end
      end
    end
  end
end
