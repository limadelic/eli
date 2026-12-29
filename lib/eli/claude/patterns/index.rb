require_relative '../../config/disk'
require_relative '../../config/utf8'
require_relative '../local/rules/check'
require_relative '../local/rows'

module Eli
  module Claude
    module Patterns
      class Index
        include Config
        LOCALS = Claude::Local::Rules::Check::LOCALS
        Rows = Claude::Local::Rows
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
