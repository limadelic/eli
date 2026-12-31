module Eli
  module Langs
    class Tongue
      WORD = 'perl|python\d*(?:\.\d+)?'.freeze
      SCRIPT = '\S*\.(?:pl|pm|py)\b'.freeze
      EXTS = { 'pl' => 'perl', 'pm' => 'perl', 'py' => 'python' }.freeze
      RUNS = [
        /\b(?<t>#{WORD})\s+-\w/,
        /\b(?<t>#{WORD})\s+(?:-\s+)?<</,
        /\b(?<t>#{WORD})\s+#{SCRIPT}/,
        /\b(?<t>#{WORD})['"]\s*,\s*['"](?:-\w|#{SCRIPT})/,
        %r{#!\S*/(?:env\s+(?:-\S+\s+)*)?(?<t>#{WORD})\b},
        %r{/(?<t>#{WORD})(?=['"\s`]|\z)}
      ].freeze

      def self.of_line(line)
        hit = RUNS.map { |run| run.match(line) }.compact.first
        hit && kind(hit[:t])
      end

      def self.of_file(file)
        EXTS[File.extname(file).delete_prefix('.')]
      end

      def self.kind(word)
        word.start_with?('perl') ? 'perl' : 'python'
      end
    end
  end
end
