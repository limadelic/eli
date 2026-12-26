module Eli
  module Fork
    class Run
      def initialize(folders)
        @folders = folders
      end

      def code
        bad = Pattern::Usage.new('fork', @folders).lines
        return refuse(bad) if bad.any?

        found = @folders.flat_map { |folder| Folder.new(folder).lines }
        found.each { |line| puts line }
        found.empty? ? 0 : 1
      end

      private

      def refuse(bad)
        bad.each { |line| warn line }
        1
      end
    end
  end
end
