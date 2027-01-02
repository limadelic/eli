require_relative '../../config/disk'
require_relative '../../output/finding'
require_relative '../reader'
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
        TEXT = 'is a new step, type: eli dsl'
        PLAIN_TEXT = 'is not plain text, write the pattern out'

        def initialize(dir, path)
          @dir = dir
          @path = path
          @files = Files.new(dir)
        end

        def findings
          news.map { |hit| finding(hit, TEXT) } + red_findings
        end

        def red_findings
          unplain.map { |hit| finding(hit, PLAIN_TEXT) }
        end

        def unplain
          return [] unless command?

          definitions.reject(&:plain)
        end

        def wide
          news
          @files.wide
        end

        def unread
          news
          @files.unread
        end

        def dsl_problem
          news
          return "#{dsl_path} #{Disk.wide}" if @files.wide.include?(dsl_path)
          return explain(dsl_path) if @files.unread.include?(dsl_path)
          return explain(folder) if @files.unread.include?(folder)
        end

        def news
          found = definitions.select(&:plain)
          taught = known + [COMMAND]
          return [] unless command?

          found.reject { |hit| taught.include?(hit.pattern) }
        end

        def folder
          parts = Disk.clean(@path).split('/')
          last = parts.rindex('features')
          last ? parts.take(last + 1).join('/') : @path
        end

        def dsl_path = Disk.join(folder, FILE)

        def dsl_file
          Disk.join(Disk.expand(folder, @dir), FILE)
        end

        private

        def finding(hit, text)
          Finding.new(hit.line, nil, "#{hit.pattern} #{text}", hit.file)
        end

        def explain(file) = Disk.unread(file, @files.full(file))

        def definitions
          @definitions ||= @files.walk(folder, '.rb').flat_map do |file|
            code = @files.read(file)
            code ? Scan.new(file, code).definitions : []
          end
        end

        def known
          @known ||= dsl_text.lines(chomp: true).reject(&:empty?)
        end

        def dsl_text
          return '' unless Disk.file?(dsl_file)

          @files.read(dsl_path) || ''
        end

        def command?
          features = Files.new(@dir).walk(folder, '.feature')
          features.any? { |file| marked?(file) }
        end

        def marked?(file)
          scenes = Reader.new(Disk.read(@files.full(file)).lines).scenarios
          scenes.any? { |scene| scene.steps.any?(&:command?) }
        rescue Utf16, SystemCallError
          false
        end
      end
    end
  end
end
