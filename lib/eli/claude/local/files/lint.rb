require_relative '../../../config/disk'
require_relative '../../../output/finding'
require_relative '../scan'

module Eli
  module Claude
    module Local
      module Files
        class Lint
          Disk = Config::Disk
          Finding = Output::Finding
          FILES = { fork: 'fork', plan: 'plan' }.freeze

          def initialize(path, file = nil)
            @path = path
            @file = FILES[file]
          end

          def findings
            found = Scan.new(
              Disk.read(@path), path: @path, file: @file
            ).offenses
            found.map do |offense|
              text = "#{offense.id} #{offense.text}"
              Finding.new(offense.line, nil, text, @path)
            end
          end
        end
      end
    end
  end
end
