# frozen_string_literal: true

When(/^> (.+)$/) do |line, *doc|
  expect_lines(doc.first, shell(line))
end

def expect_lines(doc, output)
  wants = doc.to_s.gsub('$HOME', home).lines(chomp: true)
  expect(output.lines(chomp: true)).to eq(wants)
end
