# frozen_string_literal: true

require 'fileutils'

module Globals
  BIG = {
    '@bigglobal' => %w[.claude CLAUDE.md],
    '@bigclaude' => %w[.claude skills mars CLAUDE.md]
  }.freeze

  def self.install(home, tags)
    (BIG.keys & tags).each { |tag| write(File.join(home, *BIG[tag])) }
  end

  def self.write(file)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, "# Core rules\n#{"\n" * 200}")
  end
end
