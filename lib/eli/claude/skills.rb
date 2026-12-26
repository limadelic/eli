module Eli
  module Claude
    class Skills
      NAME = %r{(\A|/)SKILL\.md\z}
      LIMITS = %w[sections steps step bullet].freeze

      def initialize(dirs, home = Dir.home)
        @dirs = dirs
        @stack = Settings::Stack.new(Dir.pwd, home)
      end

      def code
        @stack.notes.each { |note| warn note }
        return 2 if @stack.halted?

        report
      end

      private

      def report
        lines = hits.map(&:to_s)
        lines.each { |line| puts line }
        return 2 if @stack.unknown?

        lines.empty? ? 0 : 1
      end

      def hits
        files.flat_map { |file| faults(file) }
          .sort_by { |hit| [hit.file, hit.fault.line, hit.fault.text] }
      end

      def files
        @dirs.flat_map { |dir| Local::Walk.new.targets([dir]) }.grep(NAME).sort
      end

      def faults(file)
        text = Utf8.read(file)
        found = Agent::Front.new(text, 'skill', file).faults +
          links(text, file) + body(text)
        found.map { |fault| Hit.new(file, fault) }
      end

      def body(text)
        Agent::Body.new(text).faults(limits)
      end

      def limits
        Template.new('skill', Agent::Shape, config)
      rescue Error
        Template.new('skill', Agent::Shape)
      end

      def config
        @stack.merged.slice(*LIMITS)
      end

      def links(text, file)
        doc = Md::Document.new(text, File.dirname(file))
        Checks::Links.new(doc, nil, 'does not exist').faults
      end
    end
  end
end
