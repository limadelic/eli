require_relative '../../../spec_helper'

module Eli
  module Kinds
    module Claude
      RSpec.describe Skills do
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
        let(:found) do
          skills.hits(kind, file).map { |hit| [hit.file, hit.fault] }
        end
        let(:expected) { sources.map { |source| [file, source] } }

        before do
          stub(described_class::Utf8).read(file) { text }
          stub(stack).merged { config }
          mock(Agent::Front).new(text, kind.to_s, file) { front }
          stub(front).faults { ['front'] }
          stub(front).doc { front_doc }
          mock(Md::Document).new(text, '/proj/mars') { md }
          mock(described_class::Links).new(md, nil, 'does not exist') { links }
          stub(links).faults { ['link'] }
          mock(described_class::Template)
            .new('skill', Agent::Shape, limit) { template }
          mock(Agent::Body).new(text) { body }
          stub(body).faults(template) { ['body'] }
        end

        context 'with a skill' do
          before { dont_allow(Agent::Refs).new }

          it 'gives the faults in source order' do
            expect(found).to eq(expected)
          end

          it('passes only the limit keys to the template') { found }
        end

        context 'with an agent' do
          let(:kind) { :agent }
          let(:sources) { %w[front link body refs] }

          before do
            stub(Agent::Refs).new(front_doc, file, '/home') { refs }
            stub(refs).faults { ['refs'] }
          end

          it('adds the refs faults') { expect(found).to eq(expected) }
        end
      end
    end
  end
end
