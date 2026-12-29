require_relative '../../ports/utf8'
require_relative '../../schema/fault'
require_relative '../hit'

module Eli
  module Kinds
    module Local
      class Lint
        Fault = Schema::Fault
        Utf8 = Ports::Utf8
        FileHit = Kinds::Hit
        KINDS = { fork: 'fork', plan: 'plan' }.freeze

        def initialize(file, kind = nil)
          @file = file
          @kind = KINDS[kind]
        end

        def hits
          Scan.new(Utf8.read(@file), file: @file, kind: @kind).hits.map do |hit|
            fault = Fault.new(hit.line, nil, "#{hit.id} #{hit.text}")
            FileHit.new(@file, fault)
          end
        end
      end
    end
  end
end
