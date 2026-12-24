module Eli
  class Pr
    class Refs
      def initialize(git)
        @git = git
      end

      def names
        (@git.heads + done).uniq
      end

      def main?
        names.include?('main') || @git.ref?('main')
      end

      def base
        @git.ref?('main') ? 'origin/main' : 'main'
      end

      def tip(name)
        name == 'done' && @git.ref?('done') ? 'origin/done' : name
      end

      private

      def done
        @git.ref?('done') ? ['done'] : []
      end
    end
  end
end
