require_relative 'folder_files'

module RuboCop
  module Cop
    module Eli
      class FewFiles < RuboCop::Cop::Base
        include FolderFiles

        private

        def fine?(count)
          count.zero? || count >= min
        end

        def line(folder, count)
          "#{folder} has #{count} #{noun(count)}, #{min} is the least"
        end

        def min
          cop_config['Min']
        end
      end
    end
  end
end
