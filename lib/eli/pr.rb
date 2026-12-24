module Eli
  class Pr
    NOT_REPO = 'pr/repo is not a git repo'
    NO_MAIN = 'pr/main is missing'

    def self.check(dir)
      new(Git.new(dir), Config.new(dir)).lines
    end

    def initialize(git, config)
      @git = git
      @config = config
    end

    def lines
      extra = @config.branches
      return [NOT_REPO] unless @git.repo?
      return [NO_MAIN] unless refs.main?

      Branch.new(@git).lines + Strays.new(refs.names, extra).lines + sizes
    end

    private

    def refs
      Refs.new(@git)
    end

    def sizes
      names = refs.names
      Wip.new(names, diff('wip')).lines + Done.new(names, diff('done')).lines
    end

    def diff(name)
      Diff.new(@git.numstat(refs.base, refs.tip(name)))
    end
  end
end
