require_relative '../../config/stack'
require_relative '../../config/disk'
require_relative '../../output/terminal'
require_relative '../../config/utf8'
require_relative '../../output/order'
require_relative '../../claude/md/walk'
require_relative 'scan'

module Eli
  module Claude
    module Local
      class Run
        include Config
        include Output
        Walk = Eli::Claude::Md::Walk
        LOCAL = Walk::LOCAL
        MODES = %w[role gig].freeze

        def initialize(argv, dir, home)
          @argv = argv
          @dir = dir
          @home = home
          @wide = []
        end

        def code
          config = Stack.new(@dir, @home).check
          return absent if bare? && missing.any?

          [config, clean(report(findings)), absent].max
        end

        def report(found)
          found.each { |path, finding| Terminal.say(finding.at(path)) }
          unread.each { |path| Terminal.warn("#{path} cannot be read") }
          @wide.each { |path| Terminal.warn("#{path} is not UTF-8") }
          status(found)
        end

        private

        def absent
          missing.each { |name| Terminal.warn("no file #{shown(name)}") }
          missing.any? ? 2 : 0
        end

        def shown(name)
          return name if bare? || !Disk.directory?(name)

          "#{name.sub(%r{/+\z}, '')}/#{file_name}"
        end

        def clean(code)
          Terminal.say("#{names.first} is clean") if bare? && code.zero?
          code
        end

        def status(found)
          return 2 if unread.any? || @wide.any?

          found.any? ? 1 : 0
        end

        def findings
          sorted(good.flat_map { |path| pairs(path) })
        end

        def pairs(path) = scan(path).map { |finding| [path, finding] }

        def sorted(pairs)
          memo = Order.memo
          pairs.each_with_index.sort_by do |(path, finding), at|
            [memo[path], finding.line, memo[finding.id], at]
          end.map(&:first)
        end

        def scan(path)
          Scan.new(Utf8.read(path), file: path, mode: mode).findings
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
            names.select { |name| exists?(name) }
              .flat_map { |name| walked(name) }
        end

        def walked(name)
          @walked ||= {}
          @walked[name] ||= Walk.new.targets([name]).select do |path|
            path == name || Disk.directory?(path) || path.match?(LOCAL)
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
end
