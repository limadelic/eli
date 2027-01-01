require_relative '../../config/disk'
require_relative '../../output/finding'

module Eli
  module Cukes
    module Dsl
      class Steps
        include Config
        Finding = Output::Finding
        Definition = Struct.new(:file, :line, :pattern)
        COMMAND = '^> (.+)$'
        FILE = 'dsl.txt'
        TEXT = 'is a new step, only the human adds one with eli dsl'
        MARK = %r{
          \A\s*(?:Given|When|Then|And|But|step)\s*\(?\s*
          (?:/(.+?)/|%r\{(.+?)\}|"(.+?)"|'(.+?)')
        }x

        def initialize(dir, path)
          @dir = dir
          @path = path
          @wide = []
        end

        def findings
          news.map do |hit|
            Finding.new(hit.line, nil, "#{hit.pattern} #{TEXT}", hit.file)
          end
        end

        def wide
          definitions
          @wide
        end

        def news
          defs = definitions
          return [] unless defs.any? { |hit| hit.pattern == COMMAND }

          taught = known << COMMAND
          defs.reject { |hit| taught.include?(hit.pattern) }
        end

        def dsl_file
          Disk.join(full(@path), FILE)
        end

        private

        def definitions
          @definitions ||= ruby(@path).flat_map { |file| scan(file) }
        end

        def ruby(dir)
          return [] unless Disk.directory?(full(dir))

          Disk.children(full(dir)).sort.flat_map do |name|
            file = "#{dir.sub(%r{/+\z}, '')}/#{name}"
            name.end_with?('.rb') ? [file] : ruby(file)
          end
        end

        def scan(file)
          source(file).lines.each_with_index.filter_map do |text, i|
            pattern = MARK.match(text)&.captures&.compact&.first
            Definition.new(file, i + 1, pattern) if pattern
          end
        end

        def source(file)
          Disk.read(full(file))
        rescue Utf16
          @wide << file
          ''
        end

        def known
          return [] unless Disk.file?(dsl_file)

          Disk.read(dsl_file).lines(chomp: true).reject(&:empty?)
        end

        def full(file)
          Disk.expand(file, @dir)
        end
      end
    end
  end
end
