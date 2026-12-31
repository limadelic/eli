require_relative '../output/finding'

module Eli
  module Cukes
    class Code
      Finding = Output::Finding
      JSON = /\{\s*"[^"]*"\s*:/
      PROGRAM = /\b(?:perl|awk|sed|xargs)\s+[-'"]|\$\(|
        \b(?:ruby\ -e|node\ -e|python\ -c|bash\ -c|sh\ -c)\b/x
      PIPES = / \| | && /
      JSON_TEXT = 'raw JSON, write the words that the user reads'
      PROGRAM_TEXT = 'program code, write a command with a plain name'

      def initialize(rows)
        @rows = rows
      end

      def findings
        @rows.filter_map do |row|
          text = advice(row)
          Finding.new(row.line, nil, text) if text
        end
      end

      private

      def advice(row)
        return JSON_TEXT if JSON.match?(row.text)
        return PROGRAM_TEXT if program?(row)
      end

      def program?(row)
        PROGRAM.match?(row.text) || (row.command && PIPES.match?(row.text))
      end
    end
  end
end
