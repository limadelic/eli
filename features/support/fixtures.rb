# frozen_string_literal: true

require_relative 'nest'

module Fixtures
  DIR = File.expand_path('fixtures', __dir__)
  TAG = '@local:'

  def self.install(home, tags)
    tag = tags.find { |name| name.start_with?(TAG) }
    copy(home, tag.delete_prefix(TAG)) if tag
  end

  def self.copy(home, name)
    file = File.join(DIR, "#{name}.md")
    Nest.stop("unknown local tag #{TAG}#{name}") unless File.exist?(file)
    body = File.binread(file).gsub('$HOME'.b, home.b)
    File.binwrite(File.join(home, '.claude', 'skills', 'CLAUDE.local.md'), body)
  end
end
