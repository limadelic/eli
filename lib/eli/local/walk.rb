module Eli
  module Local
    class Walk
      LINTABLE = [
        %r{(\A|/)SKILL\.md\z}, %r{(\A|/)agents/[^/]+\.md\z},
        %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z}, %r{(\A|/)CLAUDE\.md\z}
      ].freeze
      SKIPPED = %w[.git .trash node_modules].freeze

      def self.open?(path)
        return File.readable?(path) unless File.directory?(path)

        File.readable?(path) && File.executable?(path)
      end

      def self.present?(path)
        File.exist?(path) || File.symlink?(path)
      end

      def targets(args)
        args.flat_map { |arg| top(arg) }
      end

      private

      def top(arg)
        return [arg] unless File.directory?(arg)

        dir(arg, [File.realpath(arg)])
      end

      def dir(path, seen)
        return [path] unless Walk.open?(path)

        names = Dir.children(path).map { |name| join(path, Utf8.of(name)) }
        names.sort.flat_map { |child| entry(child, seen) }
      end

      def entry(path, seen)
        return [] unless Walk.present?(path)
        return [] if skipped?(path)
        return enter(path, seen) if File.directory?(path)

        return [] unless lintable?(path)

        File.file?(path) || File.symlink?(path) ? [path] : []
      end

      def skipped?(path)
        SKIPPED.include?(File.basename(path)) && File.directory?(path)
      end

      def enter(path, seen)
        real = File.realpath(path)
        seen.include?(real) ? [] : dir(path, [*seen, real])
      end

      def join(dir, name)
        return name if dir == '.'

        "#{dir.sub(%r{/+\z}, '')}/#{name}"
      end

      def lintable?(path)
        full = File.expand_path(path)
        LINTABLE.any? { |pattern| pattern.match?(full) }
      end
    end
  end
end
