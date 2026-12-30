require 'pathname'
require_relative 'utf8'
require_relative 'wide'

module Eli
  module Config
    module Disk
      def self.join(*parts)
        return File.join(*parts) if parts.none? { |part| nul?(part) }

        parts.join('/')
      end

      def self.home
        Dir.home
      end

      def self.cwd
        Dir.pwd
      end

      def self.nul?(path)
        path.include?("\0")
      end

      def self.exist?(path)
        !nul?(path) && File.exist?(path)
      end

      def self.file?(path)
        !nul?(path) && File.file?(path)
      end

      def self.directory?(path)
        !nul?(path) && File.directory?(path)
      end

      def self.readable?(path)
        !nul?(path) && File.readable?(path)
      end

      def self.executable?(path)
        !nul?(path) && File.executable?(path)
      end

      def self.symlink?(path)
        !nul?(path) && File.symlink?(path)
      end

      def self.children(path)
        nul?(path) ? [] : Dir.children(path)
      end

      def self.expand(path, base = nil)
        return path if nul?(path)

        base ? File.expand_path(path, base) : File.expand_path(path)
      end

      def self.clean(path)
        nul?(path) ? path : Pathname.new(path).cleanpath.to_s
      end

      def self.dirname(path)
        nul?(path) ? path : File.dirname(path)
      end

      def self.basename(path)
        nul?(path) ? path : File.basename(path)
      end

      def self.ascend(path)
        nul?(path) ? [] : Pathname.new(path).ascend.map(&:to_s)
      end

      def self.real(path)
        return path if nul?(path.to_s)

        path = File.expand_path(path)
        Pathname.new(File.exist?(path) ? File.realpath(path) : path)
      end

      def self.bytes(path)
        File.binread(path)
      end

      def self.read(path)
        data = bytes(path)
        raise Wide, "#{path} is not UTF-8" if Utf8.wide?(data)

        Utf8.of(data)
      end

      def self.same?(path, other)
        File.realpath(path) == File.realpath(other)
      end
    end
  end
end
