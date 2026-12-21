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

When(/^> checkout (\S+)$/) do |name|
  git('checkout', '-q', name)
end

When(/^> detach$/) do
  git('checkout', '-q', '--detach')
end
