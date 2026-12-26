# frozen_string_literal: true

require 'fileutils'
require_relative 'nest'

module Fixtures
  DIR = File.expand_path('fixtures', __dir__)
  TAG = '@local:'

  def self.install(home, tags)
    tag = tags.find { |name| name.start_with?(TAG) }
    copy(home, tag.delete_prefix(TAG)) if tag
  end

  def self.copy(home, name)
    dir = File.join(DIR, name)
    return folder(home, dir) if File.directory?(dir)

    file = "#{dir}.md"
    Nest.stop("unknown local tag #{TAG}#{name}") unless File.exist?(file)
    put(home, file, 'CLAUDE.local.md')
  end

  def self.folder(home, dir)
    Dir.glob('**/*', File::FNM_DOTMATCH, base: dir).each do |rel|
      put(home, File.join(dir, rel), rel) if File.file?(File.join(dir, rel))
    end
  end

  def self.put(home, file, rel)
    path = File.join(home, '.claude', 'skills', rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, File.binread(file).gsub('$HOME'.b, home.b))
  end
end
