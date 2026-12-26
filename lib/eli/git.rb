require 'open3'

module Eli
  class Git
    def initialize(dir)
      @dir = dir
    end

    def repo?
      text, err, status = capture('rev-parse', '--is-inside-work-tree')
      return Utf8.of(text).strip == 'true' if status.success?
      return false if reason(err).match?(/\Anot a git repository/i)

      raise Error, "git: #{reason(err)}"
    end

    def branch
      git('branch', '--show-current').strip
    end

    def heads
      git('for-each-ref', 'refs/heads', '--format=%(refname:short)')
        .split("\n")
    end

    def ref?(name)
      probe('rev-parse', '--verify', '--quiet', "refs/remotes/origin/#{name}")
    end

    def numstat(base, tip)
      range = "#{base}...#{tip}"
      text, err, status = capture('diff', '--numstat', range)
      raise Error, "git diff: #{reason(err)}" unless status.success?

      Utf8.of(text)
    end

    private

    def git(*args)
      Utf8.of(capture(*args).first)
    end

    def capture(*args)
      Open3.capture3('git', '-C', @dir, *args)
    rescue Errno::ENOENT
      raise Error, 'git is not installed'
    end

    def reason(err)
      lines = Utf8.of(err).lines
      (lines.find { |line| line.start_with?('fatal: ') } || lines.first.to_s)
        .strip.delete_prefix('fatal: ')
    end

    def probe(*args)
      Open3.capture3('git', '-C', @dir, *args).last.success?
    rescue Errno::ENOENT
      raise Error, 'git is not installed'
    end
  end
end
