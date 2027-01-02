module Eli
  module Langs
    class Tongue
      WORD = 'perl|python\d*(?:\.\d+)?'.freeze
      SCRIPT = '\S*\.(?:pl|pm|py)\b'.freeze
      EXTS = { 'pl' => 'perl', 'pm' => 'perl', 'py' => 'python' }.freeze
      NOT = /(?<![\w-])(?:no|not|never|forbid|ban|don't|do\s+not)(?![\w-])/i
      SPLIT = /[;&|]|\.\s/
      CODE = /(?:`|\$\(|%x[(\[{]?|['"])\z/
      LINK = %r{://[^\s|;&'"]*\z}
      PACKAGE = /\b(?:install|add)\s+\z/
      TABLE = /\A\s*\|/
      COMMENT = /\A\s*#/
      SHEBANG = /\A\s*#!/
      PIPE = /\|\s*(?<t>#{WORD})\s*(?:\z|[-"'$<])/
      CALLER = 'system|exec|spawn|popen'.freeze
      START = /\A|[=;&|`(]|\$\(/
      CALL = /\b(?:#{CALLER})\s*\(\s*['"](?<t>#{WORD})['"]/
      BARE = /(?:#{START})\s*(?:#{CALLER})\s+['"](?<t>#{WORD})['"]/
      RUNS = [
        /\b(?<t>#{WORD})\s+-\w/,
        /\b(?<t>#{WORD})\s+-(?:\s|\z)/,
        /\b(?<t>#{WORD})\s+(?:-\s+)?<</,
        /\b(?<t>#{WORD})\s+["']?#{SCRIPT}/,
        /\b(?<t>#{WORD})\s+["']?\$/,
        /\b(?<t>#{WORD})['"]\s*,\s*['"](?:-\w|#{SCRIPT})/,
        CALL,
        BARE,
        PIPE,
        /\b(?:uv|poetry|pipx) run\s+(?:-\S+\s+)*(?<t>#{WORD})\b/,
        %r{#!\S*/(?:env\s+(?:-\S+\s+)*)?(?<t>#{WORD})\b},
        %r{/(?<t>#{WORD})(?=['"\s`]|\z)}
      ].freeze

      def self.of_line(line)
        hit = hits(line).find { |found| counts?(line[0...found.begin(:t)]) }
        hit && kind(hit[:t])
      end

      def self.comment?(line, index)
        line.match?(COMMENT) && !(index.zero? && line.match?(SHEBANG))
      end

      def self.of_file(file)
        EXTS[File.extname(file).delete_prefix('.').downcase]
      end

      def self.hits(line)
        runs(line).flat_map do |run|
          found = []
          line.scan(run) { found << Regexp.last_match }
          found
        end
      end

      def self.runs(line)
        line.match?(TABLE) ? RUNS - [PIPE] : RUNS
      end

      def self.counts?(prefix)
        return true if prefix.match?(CODE)

        !(prefix.match?(LINK) || prefix.match?(PACKAGE) || negated?(prefix))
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
