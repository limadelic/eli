require 'pathname'

module Eli
  module Claude
    class Files
      def initialize(argv)
        @argv = argv
      end

      def list
        return if @argv.empty?

        files = @argv.map { |arg| arg_files(arg) }
        files.flatten unless files.any?(&:nil?)
      end

      private

      def arg_files(arg)
        return folder(arg) if File.directory?(arg)

        return [arg] if missing?(arg)

        [arg] if Kind.of(arg) && File.file?(arg)
      end

      def missing?(arg)
        !File.exist?(arg) && (arg.end_with?('.md') || arg.include?('/'))
      end

      def folder(dir)
        Local::Walk.new.targets([dir]).select do |path|
          Kind.of(path) || File.directory?(path)
        end
      end
    end
  end
end
