require 'pathname'
require_relative 'cause'
require_relative 'utf8'
require_relative 'utf16'
require_relative '../output/error'

module Eli
  module Config
    module Disk
      NAME_MAX = 255
      NOT_THERE = [2, 20].freeze

      def self.join(*parts)
        return File.join(*parts) if parts.none? { |part| nul?(part) }

        parts.join('/')
      end

      def self.home = Utf8.of(Dir.home)

      def self.cwd
        Utf8.of(Dir.pwd)
      rescue Errno::ENOENT
        nil
      end

      def self.gone = 'this folder is gone, cd to a folder that exists'
      def self.wide = 'is not UTF-8, save it as UTF-8'
      def self.unread(shown, path) = "#{shown} cannot be read#{why(path)}"

      def self.absent(shown, path, words = nil)
        return unread(shown, path) if lost?(path)

        words || "no file #{shown}, check the path"
      end

      def self.lost?(path)
        blind?(path) || unnamed?(path) || dead?(path)
      end

      def self.why(path)
        return ', its link is dead' if dead?(path)
        return ', its name is not UTF-8' if unnamed?(path)
        return ', it is a folder' if enterable?(path)

        cause(path)
      end

      def self.cause(path) = ", #{Cause.of(fault(path))}"

      def self.fault(path)
        return if nul?(path)

        File.stat(path)
        nil
      rescue SystemCallError => error
        error.errno
      end

      def self.enterable?(path)
        directory?(path) && readable?(path) && executable?(path)
      end

      def self.dead?(path) = symlink?(path) && !exist?(path)
      def self.present?(path) = exist?(path) || symlink?(path)

      def self.blind?(path)
        errno = fault(path)
        !errno.nil? && !NOT_THERE.include?(errno)
      end

      def self.nul?(path)
        path.include?("\0")
      end

      def self.exist?(path) = !nul?(path) && File.exist?(path)
      def self.file?(path) = !nul?(path) && File.file?(path)

      def self.long?(path)
        !nul?(path) && File.basename(path).bytesize > NAME_MAX
      end

      def self.directory?(path) = !nul?(path) && File.directory?(path)
      def self.readable?(path) = !nul?(path) && File.readable?(path)
      def self.executable?(path) = !nul?(path) && File.executable?(path)
      def self.symlink?(path) = !nul?(path) && File.symlink?(path)

      def self.children(path)
        nul?(path) ? [] : Dir.children(path).map { |name| Utf8.of(name) }
      end

      def self.unnamed?(path)
        return false unless File.basename(path).include?("\uFFFD")

        !nul?(path) && !File.exist?(path)
      end

      def self.expand(path, base = nil)
        nul?(path) ? path : Utf8.of(File.expand_path(path, base || cwd))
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

        path = expand(path.to_s)
        Pathname.new(File.exist?(path) ? Utf8.of(File.realpath(path)) : path)
      end

      def self.bytes(path)
        File.binread(path)
      end

      def self.read(path)
        data = bytes(path)
        raise Utf16, "#{path} #{wide}" if Utf8.wide?(data)

        Utf8.of(data)
      end

      def self.append(path, line)
        old = file?(path) ? bytes(path) : ''
        gap = old.empty? || old.end_with?("\n") ? '' : "\n"
        File.write(path, gap + line, mode: 'a')
      end

      def self.same?(path, other)
        File.realpath(path) == File.realpath(other)
      end
    end
  end
end
