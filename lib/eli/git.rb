require 'open3'

module Eli
  class Git
    def initialize(dir)
      @dir = dir
    end

    def repo?
      git('rev-parse', '--is-inside-work-tree').strip == 'true'
    end

    def branch
      git('branch', '--show-current').strip
    end

    private

    def git(*args)
      Open3.capture3('git', '-C', @dir, *args).first
    rescue Errno::ENOENT
      ''
    end
  end
end
