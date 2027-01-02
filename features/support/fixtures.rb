# frozen_string_literal: true

require 'fileutils'
require_relative 'nest'

module Fixtures
  DIR = File.expand_path('fixtures', __dir__)
  FEATURES = "#{File.expand_path('..', __dir__)}/"
  TAG = '@local:'
  GLOBAL = '@global:'
  FEATURE_TXT = /\.(feature|rb)\.txt\z/

  def self.install(home, tags, file)
    tag = tags.find { |name| name.start_with?(TAG) }
    copy(home, tag.delete_prefix(TAG), file) if tag
    tag = tags.find { |name| name.start_with?(GLOBAL) }
    global(home, tag.delete_prefix(GLOBAL), file) if tag
  end

  def self.copy(home, name, file)
    fixture = find(name, file, true)
    Nest.stop("unknown local tag #{TAG}#{name}") unless fixture
    return folder(home, fixture, 'skills') if File.directory?(fixture)

    put(home, fixture, 'skills/CLAUDE.local.md')
  end

  def self.global(home, name, file)
    fixture = find(name, file, false)
    Nest.stop("unknown global tag #{GLOBAL}#{name}") unless fixture
    folder(home, fixture, '.')
  end

  def self.find(name, file, local)
    stem = File.expand_path(file).delete_prefix(FEATURES).chomp('.feature')
    names = local ? [name, "#{name}.md"] : [name]
    hit = near(stem, names).find { |path| File.exist?(path) }
    hit || scan(File.join(DIR, File.dirname(stem).split('/').first), names)
  end

  def self.near(stem, names)
    dirs = folders(stem).map { |dir| File.join(DIR, dir) }
    dirs.product(names).map { |dir, n| File.join(dir, n) }
  end

  def self.folders(stem)
    parts = stem.split('/')
    parts.size.downto(1).map { |size| parts.first(size).join('/') }
  end

  def self.scan(dir, names)
    hits = names.flat_map { |name| Dir.glob(File.join(dir, '**', name)) }
    return hits.first if hits.size < 2

    Nest.stop("ambiguous tag #{names.first}: #{hits.join(' ')}")
  end

  def self.folder(home, dir, base)
    Dir.glob('**/*', File::FNM_DOTMATCH, base: dir).each do |rel|
      next unless File.file?(File.join(dir, rel))

      target = File.join(base, rel.sub(FEATURE_TXT, '.\1'))
      put(home, File.join(dir, rel), target)
    end
  end

  def self.put(home, file, rel)
    path = File.join(home, '.claude', rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, File.binread(file).gsub('$HOME'.b, home.b))
  end
end
