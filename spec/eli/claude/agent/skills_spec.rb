require_relative '../../../spec_helper'

module Eli
  module Claude
    module Agent
      RSpec.describe Skills do
        Document = Md::Document

        subject(:skills) { described_class.new(stack, '/home') }

        let(:stack) { Object.new }
        let(:kind) { :skill }
        let(:yml) { described_class::SKILL }
        let(:file) { '/proj/mars/SKILL.md' }
        let(:text) { 'skill text' }
        let(:config) { { 'sections' => 7, 'other' => 1 } }
        let(:limit) { { 'sections' => 7 } }
        let(:front) { Object.new }
        let(:front_doc) { Object.new }
        let(:frontmatter) { Object.new }
        let(:naming) { Object.new }
        let(:skill_name) { Object.new }
        let(:md) { Object.new }
        let(:links) { Object.new }
        let(:body) { Object.new }
        let(:template) { Object.new }
        let(:refs) { Object.new }
        let(:sources) { %w[front link body] }
        let(:found) do
          skills.findings(kind, file).map do |finding|
            [finding.file, finding.text]
          end
        end

        def finding(text) = Output::Finding.new(1, nil, text)
        let(:expected) { sources.map { |source| [file, source] } }

        before do
          stub(described_class::Utf8).read(file) { text }
          stub(stack).merged { config }
          mock(described_class::Template)
            .new(yml, Skill::Shape) { frontmatter }
          mock(Skill::Front).new(text, frontmatter, anything) do |*, names|
            names.call(front_doc)
            front
          end
          stub(front).findings { [finding('front')] }
          stub(front).doc { front_doc }
          mock(Document).new(text, '/proj/mars') { md }
          mock(described_class::Links).new(md, nil, 'does not exist') { links }
          stub(links).findings { [finding('link')] }
          mock(described_class::Template)
            .new(described_class::SKILL, Skill::Shape, limit) { template }
          mock(Skill::Body).new(text) { body }
          stub(body).findings(template) { [finding('body')] }
        end

        context 'with a skill' do
          before do
            dont_allow(Skill::Refs).new
            mock(Skill::SkillName).new(front_doc, file) { skill_name }
            stub(skill_name).findings { [] }
            dont_allow(Naming).new
          end

          it 'gives the findings in source order' do
            expect(found).to eq(expected)
          end

          it('passes only the limit keys to the template') { found }
        end

        context 'with an agent' do
          let(:kind) { :agent }
          let(:yml) { described_class::AGENT }
          let(:sources) { %w[front link body refs] }

          before do
            stub(Skill::Refs).new(front_doc, file, '/home') { refs }
            stub(refs).findings { [finding('refs')] }
            mock(Naming).new(front_doc) { naming }
            stub(naming).findings { [] }
            dont_allow(Skill::SkillName).new
          end

          it('adds the refs findings') { expect(found).to eq(expected) }
        end
      end
    end
  end
end
