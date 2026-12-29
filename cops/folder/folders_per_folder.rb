require_relative 'folder_files'

module RuboCop
  module Cop
    module Eli
      class FoldersPerFolder < RuboCop::Cop::Base
        include FolderFiles

        private

        def counted
          folders.map { |folder| [folder, subs(folder)] }
        end

        def fine?(count)
          count <= max
        end

        def line(folder, count)
          "#{folder} has #{count} #{noun(count, 'folder')}, #{max} is the most"
        end

        def max
          cop_config['Max']
        end
      end
    end
  end
end
