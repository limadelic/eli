require_relative '../../spec_helper'

RSpec.describe Eli::Agent::Mark do
  def faults(body, want)
    text = "---\nname: mars\ndescription: Fixture.\n---\n" + body
    described_class.new(Eli::Agent::Body.new(text), want).faults
      .map { |fault| [fault.line, fault.text] }
  end

  it 'reports a step with the wrong marker' do
    expect(faults("## a\n1. one\n", '+')).to eq([[6, 'bullet 1. must be +']])
  end

  it 'reports a step with a star marker' do
    expect(faults("## a\n* one\n", '+')).to eq([[6, 'bullet * must be +']])
  end

  it 'reports a step with a plus marker' do
    expect(faults("## a\n+ one\n", '*')).to eq([[6, 'bullet + must be *']])
  end

  it 'does not report the bullet that has the wanted mark' do
    expect(faults("## a\n* one\n- two\n", '*'))
      .to eq([[7, 'bullet - must be *']])
  end

  it 'gives no fault for a dash bullet with the default dash mark' do
    expect(faults("## a\n- one\n", '-')).to eq([])
  end
end
