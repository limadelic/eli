require_relative '../../config/disk'
require_relative '../../config/utf8'
require_relative '../../kinds/local/checks/check'
require_relative '../../kinds/local/rows'

module Eli
  module Claude
    module Patterns
      class Index
        include Config
        LOCALS = Kinds::Local::Checks::Check::LOCALS
        Rows = Kinds::Local::Rows
        FILE = 'CLAUDE.local.md'.freeze
        ROW = /\A- ([^:\s]+): (.+)\z/
        attr_reader :file

        def initialize(file)
          @file = file
        end

        def pairs
          rows.uniq(&:first)
        end

        def path(name)
          pairs.to_h[name]
        end

        def names
          pairs.map(&:first)
        end

        def unread?
          Disk.file?(@file) && !Disk.readable?(@file)
        end

        private

        def rows
          Rows.new(text).to_a.select { |row| row.owner == LOCALS }
            .filter_map { |row| ROW.match(row.text)&.captures }
        end

        def text
          Disk.file?(@file) && Disk.readable?(@file) ? Utf8.read(@file) : ''
        end
      end
    end
  end
end
