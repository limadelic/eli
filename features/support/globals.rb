# frozen_string_literal: true

require 'fileutils'

module Globals
  TAG = '@bigglobal'

  def self.install(home, tags)
    return unless tags.include?(TAG)

    file = File.join(home, '.claude', 'CLAUDE.md')
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, "# Core rules\n#{"\n" * 200}")
  end
end
