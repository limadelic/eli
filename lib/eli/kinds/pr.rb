require_relative '../ports/git'
require_relative '../settings/config'

module Eli
  module Kinds
    class Pr
      Config = Settings::Config
      Git = Ports::Git
      NOT_REPO = 'pr/repo is not a git repo'
      NO_MAIN = 'pr/main is missing'

      def self.check(dir, home)
        new(Git.new(dir), Config.new(dir, home)).lines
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
          Strays.new(refs.names, extra, @rules).lines + sizes
      end

      private

      def refs
        Refs.new(@git)
      end

      def sizes
        names = refs.names
        Wip.new(names, diff('wip'), @rules).lines +
          Done.new(names, diff('done'), @rules).lines
      end

      def diff(name)
        return Diff.new('') unless refs.names.include?(name)

        Diff.new(@git.numstat(refs.base, refs.tip(name)))
      end
    end
  end
end
