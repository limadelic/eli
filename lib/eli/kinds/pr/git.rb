require 'open3'
require_relative '../../config/utf8'
require_relative '../../output/error'

module Eli
  module Kinds
    class Pr
      class Git
        Error = Output::Error
        Utf8 = Config::Utf8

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
          git('for-each-ref', 'refs/heads', '--format=%(refname:lstrip=2)')
            .split("\n")
        end

        def ref?(name)
          ref = "refs/remotes/origin/#{name}"
          probe('rev-parse', '--verify', '--quiet', ref)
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
          Open3.capture3({ 'LC_ALL' => 'C' }, 'git', '-C', @dir, *args)
        rescue Errno::ENOENT
          raise Error, 'git is not installed'
        end

        def reason(err)
          lines = Utf8.of(err).lines
          fatal = lines.find { |line| line.start_with?('fatal: ') }
          (fatal || lines.first.to_s).strip.delete_prefix('fatal: ')
        end

        def probe(*args)
          capture(*args).last.success?
        end
      end
    end
  end
end
