require_relative '../../output/terminal'
require_relative '../run'
require_relative '../local/files/lint'
require_relative 'folder'
require_relative 'forks'
require_relative 'table'
require_relative 'usage'

module Eli
  module Claude
    module Patterns
      class Word
        Terminal = Output::Terminal
        Run = Claude::Run
        LocalLint = Claude::Local::Files::Lint

        def initialize(word, folders, dir, home)
          @run = Run.new([], dir, home, LocalLint)
          @usage = Usage.new(word, folders)
          @word = word
          @paths = folders
          @folders = build(home)
        end

        def code
          bad = @usage.lines
          return refuse(bad) if bad.any?

          @run.warn_notes
          return 2 if @run.halted?

          report(lines)
        end

        def lines
          missing + findings
        end

        private

        def build(home)
          rows = Table.of(@word, @run.patterns)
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
          faults.each { |path, why| Terminal.warn("#{path} #{why}") }
          return 2 if faults.any? || @run.unknown?

          nothing
          found.empty? ? 0 : 1
        end

        def faults
          locked.map { |path| [path, 'cannot be read'] } +
            @run.wide.map { |path| [path, 'is not UTF-8'] }
        end

        def missing
          @folders.flat_map(&:lines)
        end

        def findings
          pairs = @folders.flat_map(&:files)
          names = pairs.to_h { |_, disk, label| [disk, label] }
          @run.findings(pairs).map do |found|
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
