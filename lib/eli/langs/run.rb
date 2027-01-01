require_relative '../config/disk'
require_relative '../output/terminal'
require_relative '../pr/git'
require_relative 'scan'

module Eli
  module Langs
    class Run
      include Config
      include Output
      Git = Pr::Git

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
      end

      def code
        return extra if @argv.size > 1
        return single if Disk.file?(full)
        return missing unless Disk.directory?(full)

        folder
      end

      private

      def folder
        return outside unless git.repo?

        files = git.tracked
        return none if files.empty?

        say(files.sort.map { |file| Scan.new(full, file) })
      end

      def single
        dir = Disk.dirname(full)
        return outside unless Git.new(dir).repo?

        say([Scan.new(dir, Disk.basename(full), path)])
      end

      def path
        @argv.first || '.'
      end

      def full
        Disk.expand(path, @dir)
      end

      def git
        @git ||= Git.new(full)
      end

      def say(scans)
        notes(scans)
        lines = scans.flat_map(&:findings)
        lines.each { |line| Terminal.say(line) }
        return 2 if scans.any?(&:unreadable?)

        lines.empty? ? 0 : 1
      end

      def notes(scans)
        scans.filter_map(&:note).each { |line| Terminal.warn(line) }
      end

      def missing
        Terminal.warn(Disk.absent(path, full))
        2
      end

      def outside
        Terminal.warn("not a git repo: #{path}, run eli in a git repo")
        1
      end

      def none
        Terminal.nothing(path)
        0
      end

      def extra
        Terminal.warn('usage: eli langs [PATH]')
        1
      end
    end
  end
end
