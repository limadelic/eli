# frozen_string_literal: true

require_relative 'nest'

module Modes
  TAG = '@mode:'

  def self.install(home, tags)
    each(home, tags) { |path, mode| File.chmod(mode, path) }
  end

  def self.restore(home, tags)
    each(home, tags) { |path, _| File.chmod(0o755, path) }
  end

  def self.each(home, tags)
    root = File.join(home, '.claude')
    tags.grep(/\A#{TAG}/).each do |tag|
      name, mode = tag.delete_prefix(TAG).split(':')
      yield find(root, name), mode.to_i(8)
    end
  end

  def self.find(root, name)
    hits = Dir.glob("#{root}/**/#{name}", File::FNM_DOTMATCH)
    Nest.stop("unknown mode tag #{name}") if hits.empty?
    Nest.stop("ambiguous mode tag #{name}: #{hits.join(' ')}") if hits.size > 1
    hits.first
  end
end
