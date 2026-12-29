require 'pathname'
require_relative '../../config/disk'
require_relative '../kind'
require_relative '../walk'

module Eli
  module Kinds
    module Claude
      class Files
        Disk = Config::Disk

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
            Disk.directory?(arg) || files&.any?
          end
        end

        def unrun
          loose = !ruled?
          hits = @argv.zip(@parts).select do |_, files|
            files.nil? || (loose && files.empty?)
          end
          hits.map(&:first)
        end

        private

        def arg_files(arg)
          return folder(arg) if Disk.directory?(arg)

          return [arg] if missing?(arg)

          [arg].select { |file| Kind.of(file) } if Disk.file?(arg)
        end

        def missing?(arg)
          !Disk.exist?(arg) && (arg.end_with?('.md') || arg.include?('/'))
        end

        def folder(dir)
          Walk.new.targets([dir]).select do |path|
            Kind.of(path) || Disk.directory?(path)
          end
        end
      end
    end
  end
end
