require_relative '../../config/disk'
require_relative '../../config/utf8'

module Eli
  module Claude
    module Md
      class Walk
        include Config
        LOCAL = %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z}
        LINTABLE = [
          %r{(\A|/)SKILL\.md\z}, %r{(\A|/)agents/[^/]+\.md\z},
          LOCAL, %r{(\A|/)CLAUDE\.md\z}
        ].freeze
        SKIPPED = %w[.git .trash node_modules].freeze

        def self.open?(path)
          return Disk.readable?(path) unless Disk.directory?(path)

          Disk.readable?(path) && Disk.executable?(path)
        end

        def self.present?(path)
          Disk.exist?(path) || Disk.symlink?(path)
        end

        def targets(args)
          args.flat_map { |arg| top(arg) }
        end

        private

        def top(arg)
          return [arg] unless Disk.directory?(arg)

          dir(arg, [Disk.real(arg).to_s])
        end

        def dir(path, seen)
          return [path] unless Walk.open?(path)

          names = Disk.children(path).map { |name| join(path, Utf8.of(name)) }
          names.sort.flat_map { |child| entry(child, seen) }
        end

        def entry(path, seen)
          return [] if skipped?(path)
          return enter(path, seen) if Disk.directory?(path)

          return [] unless lintable?(path)

          Disk.file?(path) || Disk.symlink?(path) ? [path] : []
        end

        def skipped?(path)
          SKIPPED.include?(File.basename(path))
        end

        def enter(path, seen)
          real = Disk.real(path).to_s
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
end
