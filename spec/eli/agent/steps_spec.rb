require_relative '../../spec_helper'

RSpec.describe Eli::Agent::Steps do
  def faults(text, max)
    body = Eli::Agent::Body.new(text)
    described_class.new(body, max).faults
      .map { |fault| [fault.line, fault.text] }
  end

  it 'reports the first step past the limit of a section' do
    text = "---\nname: few\ndescription: Fixture.\n---\n" \
           "## a\nOne.\n\nTwo.\n\nThree.\n"
    expect(faults(text, 2))
      .to eq([[10, 'steps 3 > 2, cut 1 or split the section']])
  end

  it 'gives no fault at the limit of a section' do
    expect(faults("## a\nOne.\n\nTwo.\n\nThree.\n", 3)).to eq([])
  end

  it 'counts bullets, paragraphs, tables and code as steps' do
    text = "---\nname: mixed\ndescription: Fixture.\n---\n" \
           "## a\n- one\n- two\n\nThree.\n\n| a | b |\n| - | - |\n\n" \
           "```\ncode\n```\n"
    expect(faults(text, 3))
      .to eq([[11, 'steps 5 > 3, cut 2 or split the section']])
  end
end
