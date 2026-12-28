require_relative '../disk'

module Eli
  module Local
    class Run
      MODES = %w[role gig].freeze

      def initialize(argv, dir = Dir.pwd, out: $stdout, err: $stderr)
        @argv = argv
        @dir = dir
        @out = out
        @err = err
        @wide = []
      end

      def code
        config = check_config
        return absent if bare? && missing.any?

        [config, clean(report(hits)), absent].max
      end

      def check_config
        Settings::Stack.new(@dir).check
      end

      def report(found)
        found.each { |hit| @out.puts(Utf8.show(line(*hit))) }
        unread.each { |path| @err.puts(Utf8.show("#{path} cannot be read")) }
        @wide.each { |path| @err.puts(Utf8.show("#{path} is not UTF-8")) }
        status(found)
      end

      private

      def absent
        missing.each { |name| @err.puts(Utf8.show("no file #{shown(name)}")) }
        missing.any? ? 2 : 0
      end

      def shown(name)
        return name if bare? || !Disk.directory?(name)

        "#{name.sub(%r{/+\z}, '')}/#{file_name}"
      end

      def clean(code)
        @out.puts(Utf8.show("#{names.first} is clean")) if bare? && code.zero?
        code
      end

      def status(found)
        return 2 if unread.any? || @wide.any?

        found.any? ? 1 : 0
      end

      def line(path, hit)
        "#{path}:#{hit.line} #{hit.id} #{hit.text}"
      end

      def hits
        sorted(good.flat_map { |path| scan(path).map { |hit| [path, hit] } })
      end

      def sorted(pairs)
        memo = Order.memo
        pairs.each_with_index.sort_by { |pair, at| key(memo, *pair, at) }
          .map(&:first)
      end

      def key(memo, path, hit, at) = [memo[path], hit.line, memo[hit.id], at]

      def scan(path)
        Scan.new(Utf8.read(path), file: path, mode: mode).hits
      rescue Wide
        @wide << path
        []
      end

      def good
        targets.select { |path| Walk.open?(path) }
      end

      def unread = targets.reject { |path| Walk.open?(path) }

      def targets
        @targets ||=
          names.select { |name| exists?(name) }.flat_map { |name| walked(name) }
      end

      def walked(name)
        @walked ||= {}
        @walked[name] ||= Walk.new.targets([name]).select do |path|
          path == name || Disk.directory?(path) || path.match?(CLI::LOCAL)
        end
      end

      def missing
        @missing ||= names.reject { |name| present?(name) }
      end

      def present?(name)
        return walked(name).any? if !bare? && Disk.directory?(name)

        exists?(name)
      end

      def exists?(name)
        Disk.exist?(name) && !(bare? && Disk.directory?(name))
      end

      def names
        @names ||= bare? ? [File.expand_path(file_name, @dir)] : paths
      end

      def bare?
        fork? || paths.empty?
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
