require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Skills do
  subject(:skills) { described_class.new(stack, '/home') }

  let(:stack) { Object.new }
  let(:kind) { :skill }
  let(:file) { '/proj/mars/SKILL.md' }
  let(:text) { 'skill text' }
  let(:config) { { 'sections' => 7, 'other' => 1 } }
  let(:limit) { { 'sections' => 7 } }
  let(:front) { Object.new }
  let(:front_doc) { Object.new }
  let(:md) { Object.new }
  let(:links) { Object.new }
  let(:body) { Object.new }
  let(:template) { Object.new }
  let(:refs) { Object.new }
  let(:sources) { %w[front link body] }
  let(:found) { skills.hits(kind, file).map { |hit| [hit.file, hit.fault] } }
  let(:expected) { sources.map { |source| [file, source] } }

  before do
    stub(Eli::Utf8).read(file) { text }
    stub(stack).merged { config }
    mock(Eli::Agent::Front).new(text, kind.to_s, file) { front }
    stub(front).faults { ['front'] }
    stub(front).doc { front_doc }
    mock(Eli::Md::Document).new(text, '/proj/mars') { md }
    mock(Eli::Checks::Links).new(md, nil, 'does not exist') { links }
    stub(links).faults { ['link'] }
    mock(Eli::Template).new('skill', Eli::Agent::Shape, limit) { template }
    mock(Eli::Agent::Body).new(text) { body }
    stub(body).faults(template) { ['body'] }
  end

  context 'with a skill' do
    before { dont_allow(Eli::Agent::Refs).new }

    it('gives the faults in source order') { expect(found).to eq(expected) }

    it('passes only the limit keys to the template') { found }

    it('reads no refs') { found }
  end

  context 'with an agent' do
    let(:kind) { :agent }
    let(:sources) { %w[front link body refs] }

    before do
      stub(Eli::Agent::Refs).new(front_doc, file, '/home') { refs }
      stub(refs).faults { ['refs'] }
    end

    it('adds the refs faults') { expect(found).to eq(expected) }
  end
end
