require_relative '../output/finding'

module Eli
  module Cukes
    class Code
      Finding = Output::Finding
      PROGRAM = /\b(?:perl|awk|sed|xargs)\s+[-'"]|\$\(|
        \b(?:ruby\ -e|node\ -e|python\ -c|bash\ -c|sh\ -c)\b/x
      PIPES = / \| | && /
      PROGRAM_TEXT = 'program code, write a command with a plain name'

      def initialize(rows)
        @rows = rows
      end

      def findings
        @rows.filter_map do |row|
          Finding.new(row.line, nil, PROGRAM_TEXT) if program?(row)
        end
      end

      private

      def program?(row)
        PROGRAM.match?(row.text) || (row.command && PIPES.match?(row.text))
      end
    end
  end
end
