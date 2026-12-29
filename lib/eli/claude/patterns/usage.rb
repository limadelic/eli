require_relative '../../config/disk'

module Eli
  module Claude
    module Patterns
      class Usage
        Disk = Config::Disk
        def initialize(word, folders, disk = Disk)
          @word = word
          @folders = folders
          @disk = disk
        end

        def lines
          return ["usage: #{@word} needs a folder"] if @folders.empty?

          bad = notdirs
          bad.any? ? bad : unnamed
        end

        private

        def notdirs
          @folders.reject { |folder| @disk.directory?(folder) }
            .map { |folder| "usage: #{folder} is not a folder" }
        end

        def unnamed
          @folders.select { |folder| File.expand_path(folder) == '/' }
            .map { "usage: #{@word} needs a named folder" }
        end
      end
    end
  end
end
