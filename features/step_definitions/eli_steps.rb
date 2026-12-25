# frozen_string_literal: true

When(/^> eli(?: (.+))?$/) do |args, *rest|
  raise 'missing docstring' if rest.empty?

  expect_lines(rest.first, run(args))
end

When(/^> HOME=(\S*) eli(?: (.+))?$/) do |path, args, doc|
  @home_env = path.sub(/^~/, home)
  expect_lines(doc, run(args))
end

When(/^> LC_ALL=(\S+) eli(?: (.+))?$/) do |locale, args, doc|
  @locale = locale
  expect_lines(doc, run(args))
end

When(/^> no git$/) do
  @path = ruby_path
end

When(/^> no npm eli$/) do
  @path = ruby_path
end

def ruby_path
  dir = File.join(home, 'nodeonly')
  FileUtils.mkdir_p(dir)
  File.symlink(Nest.node, File.join(dir, 'node'))
  File.symlink(RbConfig.ruby, File.join(dir, 'ruby'))
  [Nest.bin_path, dir].join(':')
end

When(/^> echo \$\?$/) do |code|
  expect(@status.to_s).to eq(code.strip)
end

When(/^> touch (.+)$/) do |path, body|
  file = File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills'))
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, "#{body.to_s.gsub('$HOME', File.realpath(home)).gsub('<U+2028>', "\u2028")}\n")
end

When(/^> bom (.+)$/) do |path|
  file = File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills'))
  File.binwrite(file, "\uFEFF".b + File.binread(file))
end

When(/^> unix2dos (.+)$/) do |path|
  file = File.join(workdir, path)
  File.binwrite(file, File.binread(file).gsub(/\r?\n/, "\r\n"))
end

When(/^> cd (.+)$/) do |path|
  @cwd = File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills'))
end

When(/^> sample \.eli\.yml from the README$/) do
  file = File.join(home, '.claude', 'skills', '.eli.yml')
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, readme_sample)
end

def readme_sample
  readme = File.expand_path('../../README.md', __dir__)
  File.read(readme)[/^```ya?ml\n(.*?)^```/m, 1] || raise('no yaml block in README')
end

def expect_lines(doc, output)
  wants = doc.to_s.gsub('$HOME', File.realpath(home)).lines(chomp: true)
  return expect(output).to be_empty if wants.empty?

  ordered(wants, output.lines(chomp: true))
end

def ordered(wants, lines)
  wants.inject(lines, &method(:after))
end

def after(lines, want)
  idx = position(lines, want)
  raise "Expected '#{want}' in output:\n#{lines.join("\n")}" unless idx

  lines.drop(idx + 1)
end

def position(lines, want)
  lines.index { |line| line.include?(want) }
end

When(/^> mac (.+)$/) do |path|
  file = File.join(workdir, path)
  File.binwrite(file, File.binread(file).gsub("\n", "\r"))
end

When(/^> lines (\d+) (.+)$/) do |count, path, *top|
  file = File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills'))
  FileUtils.mkdir_p(File.dirname(file))
  head = (top.first || '# Core rules').lines(chomp: true)
  File.write(file, "#{(head + [''] * (count.to_i - head.size)).join("\n")}\n")
end

When(/^> chmod (\d+) (.+)$/) do |mode, path|
  File.chmod(Integer(mode.to_s, 8), File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills')))
end

When(/^> ln -s (\S+) (\S+)$/) do |target, link|
  File.symlink(target, File.expand_path(link, File.join(home, '.claude', 'skills')))
end
