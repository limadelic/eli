module Eli
  class Pr
    NOT_REPO = 'pr/repo is not a git repo'.freeze

    def self.check(dir)
      new(Git.new(dir)).lines
    end

    def initialize(git)
      @git = git
    end

    def lines
      @git.repo? ? Branch.new(@git).lines : [NOT_REPO]
    end
  end
end
