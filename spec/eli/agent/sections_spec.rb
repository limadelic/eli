require_relative '../../spec_helper'

RSpec.describe Eli::Agent::Sections do
  def faults(text, max)
    body = Eli::Agent::Body.new(text)
    described_class.new(body, max).faults
      .map { |fault| [fault.line, fault.text] }
  end

  it 'reports the first heading past the limit' do
    text = "---\nname: many\ndescription: Fixture.\n---\n## a\n## b\n## c\n"
    expect(faults(text, 2)).to eq([[7, 'sections 3 > 2']])
  end

  it 'gives no fault at the limit' do
    expect(faults("## a\n## b\n", 2)).to eq([])
  end

  it 'reports a heading past a limit of 0' do
    expect(faults("## a\n", 0)).to eq([[1, 'sections 1 > 0']])
  end

  it 'counts only the headings of depth 2' do
    expect(faults("## a\n### b\n#### c\n", 1)).to eq([])
  end
end
