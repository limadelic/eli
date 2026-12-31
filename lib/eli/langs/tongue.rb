module Eli
  module Langs
    class Tongue
      WORD = 'perl|python\d*(?:\.\d+)?'.freeze
      SCRIPT = '\S*\.(?:pl|pm|py)\b'.freeze
      EXTS = { 'pl' => 'perl', 'pm' => 'perl', 'py' => 'python' }.freeze
      NOT = /\b(?:no|not|never|forbid|ban|don't|do\s+not)\b/i
      SPLIT = /[;&|]|\.\s/
      RUNS = [
        /\b(?<t>#{WORD})\s+-\w/,
        /\b(?<t>#{WORD})\s+-(?:\s|\z)/,
        /\b(?<t>#{WORD})\s+(?:-\s+)?<</,
        /\b(?<t>#{WORD})\s+["']?#{SCRIPT}/,
        /\b(?<t>#{WORD})\s+["']?\$/,
        /\b(?<t>#{WORD})['"]\s*,\s*['"](?:-\w|#{SCRIPT})/,
        /\b(?:system|exec|spawn|popen)\s*\(?\s*['"](?<t>#{WORD})['"]/,
        /\|\s*(?<t>#{WORD})\s*(?:\z|[-"'$<])/,
        /\b(?:uv|poetry|pipx) run\s+(?:-\S+\s+)*(?<t>#{WORD})\b/,
        %r{#!\S*/(?:env\s+(?:-\S+\s+)*)?(?<t>#{WORD})\b},
        %r{/(?<t>#{WORD})(?=['"\s`]|\z)}
      ].freeze

      def self.of_line(line)
        hit = hits(line).find { |found| !negated?(line[0...found.begin(:t)]) }
        hit && kind(hit[:t])
      end

      def self.of_file(file)
        EXTS[File.extname(file).delete_prefix('.').downcase]
      end

      def self.hits(line)
        RUNS.flat_map do |run|
          found = []
          line.scan(run) { found << Regexp.last_match }
          found
        end
      end

      def self.negated?(text)
        text.split(SPLIT, -1).last.to_s.match?(NOT)
      end

      def self.kind(word)
        word.start_with?('perl') ? 'perl' : 'python'
      end
    end
  end
end
