# frozen_string_literal: true

require 'fileutils'

module Fixtures
  DIR = File.expand_path('fixtures', __dir__)
  TAGS = %w[crlf cr bom].freeze

  def self.install(home, tags)
    name = (tags.map { |tag| tag.delete_prefix('@') } & TAGS).first
    return unless name

    FileUtils.cp(File.join(DIR, "#{name}.md"), File.join(home, '.claude', 'skills', 'CLAUDE.local.md'))
  end
end
