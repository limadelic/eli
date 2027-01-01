require_relative 'git'
require_relative '../config/layers/values'
require_relative 'rules'
require_relative 'branch'
require_relative 'branches'
require_relative 'refs'
require_relative 'wip'
require_relative 'done'
require_relative 'size'
require_relative 'moves/lost'

module Eli
  module Pr
    class Run
      Lost = Moves::Lost
      Values = Config::Layers::Values
      NOT_REPO = 'pr/repo is not a git repo'
      NO_MAIN = 'pr/main is missing'

      def self.check(dir, home)
        new(Git.new(dir), Values.new(dir, home)).lines
      end

      def initialize(git, config, rules = Rules.new)
        @git = git
        @config = config
        @rules = rules
      end

      def lines
        extra = @config.branches
        return [NOT_REPO] unless @git.repo?
        return [NO_MAIN] unless refs.main?

        Branch.new(@git).lines +
          Branches.new(refs.names, extra, @rules).lines + sizes + moves
      end

      private

      def refs
        Refs.new(@git)
      end

      def moves
        return [] unless refs.names.include?('wip')

        Lost.new(@git, refs.base, refs.tip('wip'), @rules.move).lines
      end

      def sizes
        names = refs.names
        Wip.new(names, size('wip'), @rules).lines +
          Done.new(names, size('done'), @rules).lines
      end

      def size(name)
        return Size.new('') unless refs.names.include?(name)

        Size.new(@git.numstat(refs.base, refs.tip(name)))
      end
    end
  end
end
