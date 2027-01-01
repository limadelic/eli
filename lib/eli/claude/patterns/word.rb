require_relative '../../output/terminal'
require_relative '../../config/disk'
require_relative '../checker'
require_relative '../local/files/lint'
require_relative 'folder'
require_relative 'forks'
require_relative 'table'
require_relative 'usage'

module Eli
  module Claude
    module Patterns
      class Word
        include Config
        Terminal = Output::Terminal
        Checker = Claude::Checker
        LocalLint = Claude::Local::Files::Lint

        def initialize(word, folders, dir, home)
          @checker = Checker.new(dir, home, LocalLint)
          @usage = Usage.new(word, folders)
          @word = word
          @paths = folders
          @folders = build(home)
        end

        def code
          bad = @usage.lines
          return refuse(bad) if bad.any?

          @checker.warn_notes
          return 2 if @checker.halted?

          report(lines)
        end

        def lines
          missing + findings
        end

        private

        def build(home)
          rows = Table.of(@word, @checker.patterns)
          klass = @word == 'fork' ? Forks : Folder
          @paths.map { |path| klass.new(@word, path, rows, home) }
        end

        def nothing
          return unless @word == 'fork'

          @paths.zip(@folders).each do |path, folder|
            Terminal.nothing(path) if folder.lines.empty? && folder.files.empty?
          end
        end

        def refuse(bad)
          bad.each { |line| Terminal.warn(line) }
          1
        end

        def report(found)
          found.each { |line| Terminal.say(line) }
          faults.each { |line| Terminal.warn(line) }
          return 2 if faults.any? || @checker.unknown?

          nothing
          found.empty? ? 0 : 1
        end

        def faults
          locked.map { |path| Disk.unread(path, path) } +
            @checker.wide.map { |path| "#{path} #{Disk.wide}" }
        end

        def missing
          @folders.flat_map(&:lines)
        end

        def findings
          pairs = @folders.flat_map(&:files)
          names = pairs.to_h { |_, disk, label| [disk, label] }
          @checker.findings(pairs).map do |found|
            found.at(names.fetch(found.file)).to_s
          end
        end

        def locked
          @folders.flat_map(&:locked)
        end
      end
    end
  end
end
