require_relative '../spec_helper'

RSpec.describe Eli::Agent::Chars do
  def faults(body, max)
    text = "---\nname: mars\ndescription: Fixture.\n---\n" + body
    described_class.new(Eli::Agent::Body.new(text), max).faults
      .map { |fault| [fault.line, fault.text] }
  end

  it 'reports a step split over two lines past the limit' do
    expect(faults("## a\naaaaaaaaaa\nbbbbbbbbbbbbbbb\n", 20))
      .to eq([[6, 'step 26 > 20, cut 6']])
  end

  it 'counts a link as its label only' do
    text = "## a\nSee [aaaaaaaaaa](https://example.com/a/very/long/address" \
           "/that/must/not/count/at/all).\n"
    expect(faults(text, 14)).to eq([[6, 'step 15 > 14, cut 1']])
  end

  it 'counts inline code as its text' do
    expect(faults("## a\nSee `bbbbbbbbbbbbbbb`.\n", 19))
      .to eq([[6, 'step 20 > 19, cut 1']])
  end

  it 'counts a hard line break as one space' do
    expect(faults("## a\nx  \ny\n\nz\\\nw\n", 2))
      .to eq([[6, 'step 3 > 2, cut 1'], [9, 'step 3 > 2, cut 1']])
  end

  it 'counts a table by its cells, not its pipes and dashes' do
    table = "## a\n| aa | bb |\n| - | - |\n| cc | dd |\n"
    expect(faults(table, 11)).to eq([])
  end

  it 'counts a table by its cells joined by one space' do
    table = "## a\n| aa | bb |\n| - | - |\n| cc | dd |\n"
    expect(faults(table, 10)).to eq([[6, 'step 11 > 10, cut 1']])
  end

  it 'counts a table in a list item by its cells' do
    table = "## a\n- | aa | bb |\n  | - | - |\n  | cc | dd |\n"
    expect(faults(table, 11)).to eq([])
  end

  it 'counts a table in a list item by its cells joined by one space' do
    table = "## a\n- | aa | bb |\n  | - | - |\n  | cc | dd |\n"
    expect(faults(table, 10)).to eq([[6, 'step 11 > 10, cut 1']])
  end

  it 'measures a step too long one time' do
    allow(Eli::Agent::Table).to receive(:plain).and_call_original
    faults("## a\naaaaaaaaaa\nbbbbbbbbbbbbbbb\n", 20)
    expect(Eli::Agent::Table).to have_received(:plain).once
  end
end
