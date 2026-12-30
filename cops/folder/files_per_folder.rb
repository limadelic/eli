require_relative 'count'

module RuboCop
  module Cop
    module Eli
      class FilesPerFolder < RuboCop::Cop::Base
        include Count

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
