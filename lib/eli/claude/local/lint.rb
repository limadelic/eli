require_relative '../../config/utf8'
require_relative '../../output/finding'
require_relative 'scan'

module Eli
  module Claude
    module Local
      class Lint
        Utf8 = Config::Utf8
        FileFinding = Output::Finding
        FILES = { fork: 'fork', plan: 'plan' }.freeze

        def initialize(path, file = nil)
          @path = path
          @file = FILES[file]
        end

        def findings
          found = Scan.new(Utf8.read(@path), path: @path, file: @file).findings
          found.map do |finding|
            text = "#{finding.id} #{finding.text}"
            FileFinding.new(finding.line, nil, text, @path)
          end
        end
      end
    end
  end
end
