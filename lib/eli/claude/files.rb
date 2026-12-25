require 'pathname'

module Eli
  module Claude
    class Files
      NAME = %r{(\A|/)CLAUDE\.md\z}

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
      end

      def list
        return if @argv.empty? || Stack.new(@dir).patterns?

        files = @argv.map { |arg| arg_files(arg) }
        files.flatten unless files.any?(&:nil?)
      end

      private

      def arg_files(arg)
        return folder(arg) if File.directory?(arg)

        [arg] if NAME.match?(arg) && (File.file?(arg) || !File.exist?(arg))
      end

      def folder(dir)
        found = Local::Walk.new.targets([dir])
        found if found.all? { |path| NAME.match?(path) }
      end
    end
  end
end
