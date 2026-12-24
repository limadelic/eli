# frozen_string_literal: true

def git(*args)
  out, status = Open3.capture2e('git', '-c', 'user.name=eli', '-c', 'user.email=eli@example.com', *args, chdir: workdir)
  raise out unless status.success?
end

When(/^> repo main$/) do
  git('init', '-q', '-b', 'main')
  File.write(File.join(workdir, 'README.md'), "# Fixture\n")
  git('add', '.')
  git('commit', '-qm', 'main')
end

When(/^> repo only wip$/) do
  git('init', '-q', '-b', 'wip')
  File.write(File.join(workdir, 'README.md'), "# Fixture\n")
  git('add', '.')
  git('commit', '-qm', 'wip')
end

When(/^> branch (\S+) adds (\d+) (files|lines)$/) do |name, count, kind|
  git('checkout', '-qb', name, 'main')
  dir = File.join(workdir, name)
  FileUtils.mkdir_p(dir)
  if kind == 'files'
    count.to_i.times { |i| File.write(File.join(dir, "#{i}.md"), "#{i}\n") }
  else
    File.write(File.join(dir, 'lines.md'), (1..count.to_i).map { |i| "#{i}\n" }.join)
  end
  git('add', '.')
  git('commit', '-qm', name)
  git('checkout', '-q', 'main')
end

When(/^> branch (\S+) adds (\d+) files of (\d+) lines each$/) do |name, count, lines|
  git('checkout', '-qb', name, 'main')
  dir = File.join(workdir, name)
  FileUtils.mkdir_p(dir)
  count.to_i.times { |i| File.write(File.join(dir, "#{i}.md"), (1..lines.to_i).map { |n| "#{n}\n" }.join) }
  git('add', '.')
  git('commit', '-qm', name)
  git('checkout', '-q', 'main')
end

When(/^> remote ahead by (\d+) files$/) do |count|
  remote = File.join(home, 'origin.git')
  git('init', '-q', '--bare', remote)
  git('remote', 'add', 'origin', remote)
  git('push', '-q', 'origin', 'main')
  git('checkout', '-qb', 'ahead', 'main')
  add_files('ahead', count.to_i)
  git('commit', '-qm', 'ahead')
  git('push', '-q', 'origin', 'ahead:main')
  git('fetch', '-q', 'origin')
  git('checkout', '-q', 'main')
  git('branch', '-qD', 'ahead')
end

When(/^> branch (\S+) adds (\d+) files on origin main$/) do |name, count|
  git('checkout', '-qb', name, 'origin/main')
  add_files(name, count.to_i)
  git('commit', '-qm', name)
  git('checkout', '-q', 'main')
end

def add_files(name, count)
  dir = File.join(workdir, name)
  FileUtils.mkdir_p(dir)
  count.times { |i| File.write(File.join(dir, "#{i}.md"), "#{i}\n") }
  git('add', '.')
end

When(/^> origin done adds (\d+) files$/) do |count|
  remote = File.join(home, 'origin.git')
  unless File.exist?(remote)
    git('init', '-q', '--bare', remote)
    git('remote', 'add', 'origin', remote)
    git('push', '-q', 'origin', 'main')
  end
  git('checkout', '-qb', 'ahead', 'main')
  add_files('ahead', count.to_i)
  git('commit', '-qm', 'ahead')
  git('push', '-q', 'origin', 'ahead:done')
  git('fetch', '-q', 'origin')
  git('checkout', '-q', 'main')
  git('branch', '-qD', 'ahead')
end

When(/^> origin has main and done of (\d+) files and (\d+) lines$/) do |count, lines|
  remote = File.join(home, 'origin.git')
  git('init', '-q', '--bare', remote)
  git('remote', 'add', 'origin', remote)
  git('push', '-q', 'origin', 'wip:main')
  git('checkout', '-qb', 'ahead', 'wip')
  add_lines('ahead', count.to_i, lines.to_i)
  git('commit', '-qm', 'ahead')
  git('push', '-q', 'origin', 'ahead:done')
  git('fetch', '-q', 'origin')
  git('checkout', '-q', 'wip')
  git('branch', '-qD', 'ahead')
end

def add_lines(name, count, lines)
  dir = File.join(workdir, name)
  FileUtils.mkdir_p(dir)
  count.times { |i| File.write(File.join(dir, "#{i}.md"), numbered(lines / count + (i < lines % count ? 1 : 0))) }
  git('add', '.')
end

def numbered(size)
  (1..size).map { |n| "#{n}\n" }.join
end

When(/^> branch (\S+) at main$/) do |name|
  git('branch', '-q', name, 'main')
end

When(/^> checkout (\S+)$/) do |name|
  git('checkout', '-q', name)
end

When(/^> detach$/) do
  git('checkout', '-q', '--detach')
end

When(/^> bare copy of main$/) do
  git('clone', '-q', '--bare', '.', 'bare.git')
end
