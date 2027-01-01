require_relative '../../config/disk'
require_relative '../../output/finding'
require_relative 'files'
require_relative 'scan'

module Eli
  module Cukes
    module Dsl
      class Steps
        include Config
        Finding = Output::Finding
        COMMAND = '^> (.+)$'
        FILE = 'dsl.txt'
        MARKED = /\A\s*(?:\*|Given|When|Then|And|But) > /
        TEXT = 'is a new step, only the human adds one with eli dsl'

        def initialize(dir, path)
          @dir = dir
          @path = path
          @files = Files.new(dir)
        end

        def findings
          news.map do |hit|
            Finding.new(hit.line, nil, "#{hit.pattern} #{TEXT}", hit.file)
          end
        end

        def wide
          news
          @files.wide
        end

        def unread
          news
          @files.unread
        end

        def news
          found = definitions
          taught = known + [COMMAND]
          return [] unless command?

          found.reject { |hit| taught.include?(hit.pattern.rstrip) }
        end

        def dsl_file
          Disk.join(Disk.expand(folder, @dir), FILE)
        end

        private

        def folder
          parts = Disk.clean(@path).split('/')
          last = parts.rindex('features')
          last ? parts.take(last + 1).join('/') : @path
        end

        def definitions
          @definitions ||= @files.walk(folder, '.rb').flat_map do |file|
            code = @files.read(file)
            code ? Scan.new(file, code).definitions : []
          end
        end

        def known
          @known ||= dsl_text.lines(chomp: true).map(&:rstrip).reject(&:empty?)
        end

        def dsl_text
          return '' unless Disk.file?(dsl_file)

          @files.read(Disk.join(folder, FILE)) || ''
        end

        def command?
          Files.new(@dir).walk(folder, '.feature').any? { |file| marked?(file) }
        end

        def marked?(file)
          Disk.read(@files.full(file)).lines.any? { |line| MARKED.match?(line) }
        rescue Utf16, SystemCallError
          false
        end
      end
    end
  end
end
