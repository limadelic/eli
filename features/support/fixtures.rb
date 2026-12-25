# frozen_string_literal: true

require 'fileutils'
require_relative 'nest'

module Fixtures
  DIR = File.expand_path('fixtures', __dir__)
  TAG = '@local:'
  GLOBAL = '@global:'

  def self.install(home, tags)
    tag = tags.find { |name| name.start_with?(TAG) }
    copy(home, tag.delete_prefix(TAG)) if tag
    tag = tags.find { |name| name.start_with?(GLOBAL) }
    global(home, tag.delete_prefix(GLOBAL)) if tag
  end

  def self.copy(home, name)
    dir = File.join(DIR, name)
    return folder(home, dir, 'skills') if File.directory?(dir)

    file = "#{dir}.md"
    Nest.stop("unknown local tag #{TAG}#{name}") unless File.exist?(file)
    put(home, file, 'skills/CLAUDE.local.md')
  end

  def self.global(home, name)
    dir = File.join(DIR, name)
    Nest.stop("unknown global tag #{GLOBAL}#{name}") unless File.directory?(dir)
    folder(home, dir, '.')
  end

  def self.folder(home, dir, base)
    Dir.glob('**/*', File::FNM_DOTMATCH, base: dir).each do |rel|
      next unless File.file?(File.join(dir, rel))

      put(home, File.join(dir, rel), File.join(base, rel))
    end
  end

  def self.put(home, file, rel)
    path = File.join(home, '.claude', rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, File.binread(file).gsub('$HOME'.b, home.b))
  end
end
