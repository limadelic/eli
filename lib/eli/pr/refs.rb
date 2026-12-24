module Eli
  class Pr
    class Refs
      def initialize(git)
        @git = git
      end

      def main?
        @git.heads.include?('main') || @git.ref?('main')
      end
    end
  end
end
