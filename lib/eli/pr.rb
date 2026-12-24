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
      return [NO_MAIN] unless Refs.new(@git).main?

      Branch.new(@git).lines + Strays.new(Refs.new(@git).names, extra).lines
    end
  end
end
