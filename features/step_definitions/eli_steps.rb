# frozen_string_literal: true

When(/^> (.+)$/) do |line, *doc|
  expect_lines(doc.first, shell(line))
end

When(/^> touch (.+)$/) do |path, body|
  file = File.expand_path(path.sub(/^~/, home), File.join(home, '.claude', 'skills'))
  FileUtils.mkdir_p(File.dirname(file))
  File.write(file, "#{body.to_s.gsub('$HOME', home).gsub('<U+2028>', "\u2028")}\n")
end

def expect_lines(doc, output)
  wants = doc.to_s.gsub('$HOME', home).lines(chomp: true)
  expect(output.lines(chomp: true)).to eq(wants)
end
