module Eli
  module Kinds
    class Pr
      class Branch
        def initialize(git)
          @git = git
        end

        def lines
          name == 'wip' ? [] : ["pr/branch is #{label}, use wip"]
        end

        private

        def name
          @git.branch
        end

        def label
          name.empty? ? 'detached' : name
        end
      end
    end
  end
end
