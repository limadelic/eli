require_relative '../config/disk'
require_relative '../output/terminal'
require_relative 'features'
require_relative 'reader'
require_relative 'legible'
require_relative 'runs'
require_relative 'dsl/steps'

module Eli
  module Cukes
    class Run
      include Config
      include Output

      NoBash = Runs::NoBash
      Steps = Dsl::Steps

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
        @wide = []
        @unread = []
      end

      def code
        checked
      rescue NoBash => error
        Terminal.warn(error.message)
        1
      end

      private

      def checked
        return extra if @argv.size > 1
        return missing unless Disk.exist?(full(path))

        report(Features.new(@dir).files(path).sort)
      end

      def path
        @argv.first || 'features'
      end

      def report(list)
        out = found(list) + new_steps(list)
        out.each { |line| Terminal.say(line) }

        return 2 if broken?(list)

        out.empty? ? 0 : 1
      end

      def broken?(list)
        @wide.any? || @unread.any? || list.any? { |file| unreadable?(file) }
      end

      def new_steps(list)
        dsl = Steps.new(@dir, path)
        collect(dsl, list)
        dsl.findings.map(&:to_s)
      end

      def collect(dsl, list)
        @wide.concat(dsl.wide)
        @unread.concat(dsl.unread)
        dsl.wide.each { |file| notice("#{file} #{Disk.wide}") }
        unseen(dsl.unread, list).each { |file| show_unread(file) }
      end

      def unseen(files, list) = files.reject { |file| list.include?(file) }

      def show_unread(file) = notice(Disk.unread(file, full(file)))

      def found(list)
        Terminal.nothing(path) if list.empty?
        list.flat_map { |file| findings(file) }
      end

      def full(file)
        Disk.expand(file, @dir)
      end

      def unreadable?(file)
        Disk.directory?(full(file)) || !Disk.readable?(full(file))
      end

      def missing
        Terminal.warn(gone)
        2
      end

      def gone
        return Disk.absent(path, full(path), nofeatures) if @argv.empty?

        Disk.absent(path, full(path))
      end

      def nofeatures
        'no file features, give the folder of your .feature files'
      end

      def extra
        Terminal.warn('usage: eli cukes [PATH]')
        1
      end

      def findings(file)
        return notice(Disk.unread(file, full(file))) if unreadable?(file)

        in_order(checks(scenarios(file))).map { |hit| hit.at(file).to_s }
      rescue Utf16
        @wide << file
        notice("#{file} #{Disk.wide}")
      end

      def checks(scenes)
        Legible.new(scenes).findings + Runs.new(scenes).findings
      end

      def in_order(hits)
        hits.each_with_index.sort_by { |hit, i| [hit.line, i] }.map(&:first)
      end

      def notice(line)
        Terminal.warn(line)
        []
      end

      def scenarios(file)
        scenes = Reader.new(Disk.read(full(file)).lines).scenarios
        Terminal.nothing(file) if scenes.empty?
        scenes
      end
    end
  end
end
