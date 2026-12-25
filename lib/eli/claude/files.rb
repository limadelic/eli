require 'find'
require 'pathname'

module Eli
  module Claude
    class Files
      NAME = %r{(\A|/)CLAUDE\.md\z}
      KIND = %r{(\A|/)(SKILL|CLAUDE[^/]*)\.md\z|(\A|/)agents/[^/]+\.md\z}

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
      end

      def list
        return if @argv.empty? || config?

        files = @argv.map { |arg| arg_files(arg) }
        files.flatten.sort unless files.any?(&:nil?)
      end

      private

      def config?
        ancestors.any? { |dir| File.exist?(File.join(dir, '.eli.yml')) }
      end

      def ancestors
        skills = File.join(Dir.home, '.claude', 'skills')
        Pathname.new(@dir).ascend.map(&:to_s) + [skills]
      end

      def arg_files(arg)
        return folder(arg) if File.directory?(arg)

        [arg] if NAME.match?(arg) && plain?(arg)
      end

      def plain?(arg)
        return !File.symlink?(arg) unless File.exist?(arg)

        File.file?(arg) && !File.symlink?(arg) && File.readable?(arg)
      end

      def folder(dir)
        all = walk(dir)
        return if all.any? { |path| File.symlink?(path) }

        found = all.select { |path| KIND.match?(path) }
        found if found.any? && found.all? { |path| NAME.match?(path) }
      end

      def walk(dir)
        Find.find(dir, ignore_error: false).to_a
      rescue SystemCallError
        []
      end
    end
  end
end
