require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Lint do
  let(:template) { Eli::Template.new('claude', Eli::Claude::Shape) }

  def lint(text)
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'CLAUDE.md')
      File.write(file, text)
      described_class.new(file, template).hits.map(&:to_s)
        .map { |line| line.delete_prefix("#{file}:") }
    end
  end

  it 'flags a top level bullet with another mark' do
    expect(lint("* one\n")).to eq(['1 bullet * must be -'])
  end

  it 'flags a numbered top level item' do
    expect(lint("1. one\n")).to eq(['1 bullet 1. must be -'])
  end

  it 'skips nested items and fenced code' do
    expect(lint("- one\n  * two\n```\n* three\n```\n")).to eq([])
  end

  it 'flags a dead relative link' do
    expect(lint("[a](nope.md)\n")).to eq(['1 link nope.md does not exist'])
  end

  it 'flags a size over the limit at line 201' do
    expect(lint("x\n" * 201)).to eq(['201 size 201 > 200'])
  end

  it 'gives no size fault at 200' do
    expect(lint("x\n" * 200)).to eq([])
  end

  it 'counts the lines of a front pair in the size' do
    expect(lint("---\n---\n#{"x\n" * 199}")).to eq(['201 size 201 > 200'])
  end

  it 'reads a front pair in full' do
    expect(lint("---\n* one\n---\n")).to eq(['2 bullet * must be -'])
  end
end
