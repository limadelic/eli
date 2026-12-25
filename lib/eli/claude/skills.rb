module Eli
  module Claude
    class Skills
      NAME = %r{(\A|/)SKILL\.md\z}

      def initialize(dirs)
        @dirs = dirs
      end

      def code
        lines = hits.map(&:to_s)
        lines.each { |line| puts line }
        lines.empty? ? 0 : 1
      end

      private

      def hits
        files.flat_map { |file| faults(file) }
          .sort_by { |hit| [hit.file, hit.fault.line, hit.fault.text] }
      end

      def files
        @dirs.flat_map { |dir| Local::Walk.new.targets([dir]) }.grep(NAME).sort
      end

      def faults(file)
        text = Utf8.read(file)
        found = Agent::Front.new(text, 'skill', file).faults + links(text, file)
        found.map { |fault| Hit.new(file, fault) }
      end

      def links(text, file)
        doc = Md::Document.new(text, File.dirname(file))
        Checks::Links.new(doc, nil, 'does not exist').faults
      end
    end
  end
end
