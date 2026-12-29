require_relative '../../config/utf8'
require_relative '../../output/finding'
require_relative 'scan'

module Eli
  module Claude
    module Local
      class Lint
        Utf8 = Config::Utf8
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
            FileFinding.new(finding.line, nil, text, @file)
          end
        end
      end
    end
  end
end
