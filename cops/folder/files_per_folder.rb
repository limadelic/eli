require_relative 'folder_files'

module RuboCop
  module Cop
    module Eli
      class FilesPerFolder < RuboCop::Cop::Base
        include FolderFiles

        private

        def counted
          folders.map { |folder| [folder, files(folder) + subs(folder)] }
        end

        def line(folder, count)
          kids = subs(folder)
          own = count - kids
          said = "#{own} #{noun(own)} and #{kids} #{noun(kids, 'folder')}"
          "#{folder} has #{said}, #{max} is the most"
        end
      end
    end
  end
end
