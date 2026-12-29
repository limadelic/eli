require_relative 'rules/picks'
require_relative 'texts'
require_relative 'rows'

module Eli
  module Claude
    module Local
      class Scan
        Picks = Rules::Picks
        FORK = %r{(\A|/)CLAUDE\.local\.[^/]+\.md\z}

        def initialize(text, texts = Texts.new, path: nil, mode: nil, file: nil)
          @rows, @loose = Rows.new(text).both
          @texts, @text = texts, text
          @path = path
          @mode = mode
          @file = file || (FORK.match?(path.to_s) ? 'fork' : 'core')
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
          Picks.new(@texts, @file, @path, @text, @mode).all
        end

        def feed(check)
          check.wide? ? [*@rows, *@loose] : @rows
        end
      end
    end
  end
end
