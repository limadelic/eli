module Eli
  module Local
    class Walk
      LINTABLE = [
        %r{(\A|/)SKILL\.md\z}, %r{(\A|/)agents/[^/]+\.md\z},
        %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z}, %r{(\A|/)CLAUDE\.md\z}
      ].freeze

      def targets(args)
        args.flat_map { |arg| top(arg) }
      end

      private

      def top(arg)
        return [arg] unless File.directory?(arg)

        dir(arg, [File.realpath(arg)])
      end

      def dir(path, seen)
        return [path] unless File.readable?(path)

        names = Dir.children(path).map { |name| join(path, Utf8.of(name)) }
        names.sort.flat_map { |child| entry(child, seen) }
      end

      def entry(path, seen)
        return [] unless File.exist?(path)
        return enter(path, seen) if File.directory?(path)

        lintable?(path) && File.file?(path) ? [path] : []
      end

      def enter(path, seen)
        real = File.realpath(path)
        seen.include?(real) ? [] : dir(path, [*seen, real])
      end

      def join(dir, name)
        "#{dir.sub(%r{/+\z}, '')}/#{name}".delete_prefix('./')
      end

      def lintable?(path)
        full = File.expand_path(path)
        LINTABLE.any? { |pattern| pattern.match?(full) }
      end
    end
  end
end
