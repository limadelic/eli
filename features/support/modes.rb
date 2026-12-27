# frozen_string_literal: true

module Modes
  TAG = '@mode:'

  def self.install(home, tags)
    each(home, tags) { |path, mode| File.chmod(mode, path) }
  end

  def self.restore(home, tags)
    each(home, tags) { |path, _| File.chmod(0o755, path) }
  end

  def self.each(home, tags)
    tags.grep(/\A#{TAG}/).each do |tag|
      rel, mode = tag.delete_prefix(TAG).split(':')
      yield File.join(home, '.claude', 'skills', rel), mode.to_i(8)
    end
  end
end
