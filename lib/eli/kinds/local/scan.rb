require_relative 'checks/picks'

module Eli
  module Kinds
    module Local
      class Scan
        Picks = Checks::Picks
        FORK = %r{(\A|/)CLAUDE\.local\.[^/]+\.md\z}

        def initialize(text, rules = Rules.new, file: nil, mode: nil, kind: nil)
          @rows, @loose = Rows.new(text).both
          @rules, @text = rules, text
          @file = file
          @mode = mode
          @kind = kind || (FORK.match?(file.to_s) ? 'fork' : 'core')
        end

        def findings
          found = picks.flat_map { |check| check.findings(feed(check)) }
          ordered = found.each_with_index.sort_by do |finding, at|
            [finding.line, finding.id, at]
          end
          ordered.map(&:first)
        end

        private

        def picks
          Picks.new(@rules, @kind, @file, @text, @mode).all
        end

        def feed(check)
          check.wide? ? [*@rows, *@loose] : @rows
        end
      end
    end
  end
end
