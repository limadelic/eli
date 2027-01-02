module Eli
  module Pr
    class Refs
      def initialize(git)
        @git = git
      end

      def names
        all = (@git.heads + done).uniq
        return all unless all.include?('done') && merged?

        all - ['done']
      end

      def main?
        names.include?('main') || @git.ref?('main')
      end

      def base
        @git.ref?('main') ? 'origin/main' : 'heads/main'
      end

      def tip(name)
        name == 'done' && @git.ref?('done') ? 'origin/done' : "heads/#{name}"
      end

      private

      def merged?
        @merged = @git.merged?(base, tip('done')) unless defined?(@merged)
        @merged
      end

      def done
        @git.ref?('done') ? ['done'] : []
      end
    end
  end
end
