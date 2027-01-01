require_relative '../output/command'
require_relative '../config/utf8'
require_relative '../output/error'

module Eli
  module Pr
    class Git
      Error = Output::Error
      Utf8 = Config::Utf8
      Command = Output::Command
      Missing = Command::Missing

      def initialize(dir)
        @dir = dir
      end

      def repo?
        text, err, status = capture('rev-parse', '--is-inside-work-tree')
        return Utf8.of(text).strip == 'true' if status.success?
        return false if reason(err).match?(/\Anot a git repository/i)

        raise Error, "git: #{reason(err)}"
      end

      def shallow?
        git('rev-parse', '--is-shallow-repository').strip == 'true'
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
        text, err, status = capture('diff', '--numstat', '-M', range)
        raise Error, "git diff: #{reason(err)}" unless status.success?

        Utf8.of(text)
      end

      def status(base, tip, move)
        flags = ['--name-status', '-z', "-M#{move}%"]
        text, err, status = capture('diff', *flags, "#{base}...#{tip}")
        raise Error, "git diff: #{reason(err)}" unless status.success?

        rows(Utf8.of(text).split("\0"))
      end

      def tracked
        git('ls-files', '-z').split("\0")
      end

      def base(main, tip)
        text, err, status = capture('merge-base', main, tip)
        raise Error, "git merge-base: #{reason(err)}" unless status.success?

        Utf8.of(text).chomp
      end

      def merged?(main, tip)
        text, _err, status = capture('merge-tree', '--write-tree', main, tip)
        return false unless status.success?

        Utf8.of(text).strip == git('rev-parse', "#{main}^{tree}").strip
      end

      def show(rev, path)
        text, err, status = capture('show', "#{rev}:#{path}")
        raise Error, "git show: #{reason(err)}" unless status.success?

        Utf8.of(text)
      end

      private

      def rows(tokens)
        return [] if tokens.empty?

        size = tokens.first.match?(/\A[RC]/) ? 3 : 2
        [tokens.first(size), *rows(tokens.drop(size))]
      end

      def git(*args)
        Utf8.of(capture(*args).first)
      end

      def capture(*args)
        result = Command.run(['git', '-C', @dir, *args], { 'LC_ALL' => 'C' })

        raise Error, 'git is not installed' if result.last.is_a?(Missing)

        result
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
