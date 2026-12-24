module Eli
  module Local
    class Run
      MODES = %w[role gig].freeze

      def initialize(argv, dir = Dir.pwd, out: $stdout, err: $stderr)
        @argv = argv
        @dir = dir
        @out = out
        @err = err
      end

      def code
        check_config
        return missing_files if missing.any?

        clean(report(hits))
      end

      def check_config
        Config.new(@dir).branches
      end

      def report(found)
        found.each { |hit| @out.puts(line(*hit)) }
        unread.each { |path| @err.puts("#{path} cannot be read") }
        status(found)
      end

      private

      def missing_files
        missing.each { |name| @err.puts("no file #{name}") }
        2
      end

      def clean(code)
        @out.puts("#{names.first} is clean") if bare? && code.zero?
        code
      end

      def status(found)
        return 2 if unread.any?

        found.any? ? 1 : 0
      end

      def line(path, hit)
        "#{path}:#{hit.line} #{hit.id} #{hit.text}"
      end

      def hits
        sorted(good.flat_map { |path| scan(path).map { |hit| [path, hit] } })
      end

      def sorted(pairs)
        pairs.each_with_index.sort_by { |pair, at| key(*pair, at) }.map(&:first)
      end

      def key(path, hit, at)
        [Order.key(path), hit.line, Order.key(hit.id), at]
      end

      def scan(path)
        Scan.new(File.binread(path), file: path, mode: mode).hits
      end

      def good
        targets.select { |path| File.readable?(path) }
      end

      def unread
        targets.reject { |path| File.readable?(path) }
      end

      def targets
        @targets ||= Walk.new.targets(names)
      end

      def missing
        names.reject { |name| bare? ? file?(name) : File.exist?(name) }
      end

      def file?(name)
        File.exist?(name) && !File.directory?(name)
      end

      def names
        @names ||= bare? ? [File.expand_path(file_name, @dir)] : paths
      end

      def bare?
        fork? || @argv.empty?
      end

      def fork?
        @argv[0] == 'fork'
      end

      def file_name
        parts = ['CLAUDE.local', fork? ? @argv[1] : nil, 'md']
        parts.compact.reject(&:empty?).join('.')
      end

      def mode
        MODES.include?(@argv[0]) ? @argv[0] : nil
      end

      def paths
        mode ? @argv.drop(1) : @argv
      end
    end
  end
end
