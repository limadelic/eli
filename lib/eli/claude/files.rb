require 'pathname'

module Eli
  module Claude
    class Files
      def initialize(argv)
        @argv = argv
        @parts = argv.map { |arg| arg_files(arg) }
      end

      def list
        return if @argv.empty? || @parts.any?(&:nil?)

        @parts.flatten
      end

      def ruled?
        @argv.zip(@parts).any? do |arg, files|
          File.directory?(arg) || files&.any?
        end
      end

      def unrun
        loose = !ruled?
        pairs = @argv.zip(@parts)
        hits = pairs.select { |_, files| files.nil? || (loose && files.empty?) }
        hits.map(&:first)
      end

      private

      def arg_files(arg)
        return folder(arg) if File.directory?(arg)

        return [arg] if missing?(arg)

        [arg].select { |file| Kind.of(file) } if File.file?(arg)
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
