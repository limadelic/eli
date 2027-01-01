# frozen_string_literal: true

require 'fileutils'
require 'open3'

class Repo
  GIT = %w[
    git -c user.name=eli -c user.email=eli@example.com -c commit.gpgsign=false
  ].freeze
  GIT_ENV = {
    'GIT_CONFIG_GLOBAL' => File::NULL,
    'GIT_CONFIG_NOSYSTEM' => '1',
    'COLUMNS' => nil
  }.freeze

  def initialize(dir)
    @dir = dir
  end

  def init(name)
    git('init', '-q', '-b', name)
    File.write(File.join(@dir, 'README.md'), "# Fixture\n")
    save(name, 'README.md')
  end

  def branch(name, files, lines = files, base = 'main')
    git('checkout', '-qb', name, base)
    grow(name, files, lines)
    git('checkout', '-q', 'main')
    self
  end

  def tag(name)
    git('tag', name)
    self
  end

  def at_main(name)
    git('branch', '-q', name, 'main')
    self
  end

  def remote(name, files, lines = files, base = 'main')
    git('checkout', '-q', '--detach', base)
    grow(name, files, lines)
    git('update-ref', "refs/remotes/origin/#{name}", 'HEAD')
    git('checkout', '-q', '-')
    self
  end

  def on(name)
    git('checkout', '-q', name)
    self
  end

  def detach
    git('checkout', '-q', '--detach')
    self
  end

  def commit(path, text)
    File.write(File.join(@dir, path), text)
    save('edit', path)
  end

  def move(from, to, text = nil)
    FileUtils.mkdir_p(File.dirname(File.join(@dir, to)))
    git('mv', from, to)
    File.write(File.join(@dir, to), text) if text
    save('move', to)
  end

  def start(name)
    git('checkout', '-qb', name)
    self
  end

  def remove(path)
    git('rm', '-q', path)
    git('commit', '-qm', 'remove')
    self
  end

  private

  def git(*args)
    out, status = Open3.capture2e(GIT_ENV, *GIT, *args, chdir: @dir)
    raise out unless status.success?
  end

  def save(name, path)
    git('add', path)
    git('commit', '-qm', name)
    self
  end

  def grow(name, files, lines)
    dir = File.join(@dir, name)
    FileUtils.mkdir_p(dir)
    sizes(files, lines).each_with_index { |size, i| write_file(dir, i, size) }
    save(name, name)
  end

  def write_file(dir, index, size)
    text = (1..size).map { |n| "#{n}\n" }.join
    File.write(File.join(dir, "#{index}.md"), text)
  end

  def sizes(files, lines)
    per, extra = lines.divmod(files)
    Array.new(files) { |i| per + (i < extra ? 1 : 0) }
  end
end
