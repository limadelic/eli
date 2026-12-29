require_relative '../../ports/utf8'
require_relative '../../output/finding'

module Eli
  module Kinds
    module Local
      class Lint
        Utf8 = Ports::Utf8
        FileFinding = Output::Finding
        KINDS = { fork: 'fork', plan: 'plan' }.freeze

        def initialize(file, kind = nil)
          @file = file
          @kind = KINDS[kind]
        end

        def findings
          found = Scan.new(Utf8.read(@file), file: @file, kind: @kind).findings
          found.map do |finding|
            text = "#{finding.id} #{finding.text}"
            FileFinding.new(finding.line, nil, text).at(@file)
          end
        end
      end
    end
  end
end
