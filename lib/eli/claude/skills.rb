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
        Agent::Front.new(Utf8.read(file), 'skill', file).faults.map do |fault|
          Hit.new(file, fault)
        end
      end
    end
  end
end
