require_relative 'git'
require_relative '../config/layers/values'
require_relative '../output/error'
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
      Error = Output::Error
      NOT_REPO = 'pr/repo is not a git repo, run eli in a git repo'
      NO_MAIN = 'pr/main is missing, fetch main first'
      NO_BASE = 'no merge base'
      SHALLOW = 'pr/repo is shallow, run git fetch --unshallow origin ' \
                "'+refs/heads/*:refs/remotes/origin/*'"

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
        return no_main unless refs.main?

        Branch.new(@git).lines +
          Branches.new(refs.names, extra, @rules).lines + diffs
      end

      private

      def refs
        @refs ||= Refs.new(@git)
      end

      def no_main
        @git.shallow? ? [SHALLOW] : [NO_MAIN]
      end

      def diffs
        sizes + moves
      rescue Error => error
        raise error unless @git.shallow? && error.message.include?(NO_BASE)

        [SHALLOW]
      end

      def moves
        return [] unless refs.names.include?('wip')

        Lost.new(@git, refs.base, refs.tip('wip'), @rules.move).lines
      end

      def sizes
        names = refs.names
        done = size('done')
        Wip.new(wip_names(names, done), size('wip'), @rules).lines +
          Done.new(names, done, @rules).lines
      end

      def wip_names(names, done)
        done.files.zero? ? names - ['done'] : names
      end

      def size(name)
        return Size.new('') unless refs.names.include?(name)

        Size.new(@git.numstat(refs.base, refs.tip(name)))
      end
    end
  end
end
