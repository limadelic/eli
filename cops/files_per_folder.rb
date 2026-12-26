require_relative 'folder_files'

module RuboCop
  module Cop
    module Eli
      class FilesPerFolder < RuboCop::Cop::Base
        include FolderFiles

        private

        def fine?(count)
          count <= max
        end

        def line(folder, count)
          "#{folder} has #{count} #{noun(count)}, #{max} is the most"
        end

        def max
          cop_config['Max']
        end
      end
    end
  end
end
