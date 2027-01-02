require_relative '../../spec_helper'

module Eli
  module Claude
    RSpec.describe Checker do
      subject(:checker) { described_class.new('/proj', '/home', locals) }

      let(:paths) { %w[mars/SKILL.md moon/SKILL.md] }
      let(:pairs) { paths.map { |path| [:skill, path] } }
      let(:got) { checker.findings(pairs).map(&:to_s) }
      let(:found) { {} }
      let(:halted) { false }
      let(:unknown) { false }
      let(:memo) { Hash.new { |_, text| text } }
      let(:patterns) { { 'duo' => 5 } }
      let(:stack) { Object.new }
      let(:skills) { Object.new }
      let(:locals) { Object.new }
      let(:template) { Object.new }
      let(:one) { finding(paths[0], 1, 'bullet') }
      let(:two) { finding(paths[1], 1, 'bullet') }

      before do
        stub(Config::Layers::Stack).new('/proj', '/home') { stack }
        stub(Agent::Skills).new(stack, '/home') { skills }
        stub(Checker::Template).new(Checker::PATH, anything) { template }
        stub(Md::Walk).open? { true }
        stub(Output::Order).memo { memo }
        stub(stack).halted? { halted }
        stub(stack).unknown? { unknown }
        stub(stack).patterns { patterns }
        stub(skills).findings(:skill, anything) { |_, path| answer(path) }
      end

      def finding(path, line, text)
        Output::Finding.new(line, nil, text).at(path)
      end

      def answer(path)
        found.fetch(path, [])
      end

      it 'gives the patterns of the stack' do
        expect(checker.patterns).to eq(patterns)
      end

      it('tells if the stack halted') { expect(checker.halted?).to eq(halted) }

      it 'tells if a key is unknown' do
        expect(checker.unknown?).to eq(unknown)
      end

      context 'with findings out of order' do
        let(:paths) { %w[moon/SKILL.md mars/SKILL.md] }
        let(:moon) { finding('moon/SKILL.md', 1, 'x') }
        let(:mars) { finding('mars/SKILL.md', 2, 'x') }
        let(:found) { { paths[0] => [moon], paths[1] => [mars] } }
        let(:want) { [mars, moon].map(&:to_s) }

        it('sorts the findings by file first') { expect(got).to eq(want) }
      end

      context 'with two rules on one line' do
        let(:link) { finding(paths[0], 1, 'link') }
        let(:found) { { paths[0] => [link, one] } }
        let(:want) { [one, link].map(&:to_s) }

        it('sorts the findings by rule') { expect(got).to eq(want) }
      end

      context 'with a skill at any path' do
        let(:paths) { %w[notes.md] }
        let(:found) { { 'notes.md' => [one] } }

        it 'checks it as a skill by its slot' do
          expect(got).to eq([one.to_s])
        end
      end

      context 'with a memo that ignores case' do
        let(:paths) { %w[Moon/SKILL.md mars/SKILL.md] }
        let(:memo) { Hash.new { |_, text| text.downcase } }
        let(:found) { { paths[0] => [one], paths[1] => [two] } }
        let(:want) { [two, one].map(&:to_s) }

        it('sorts the files without case') { expect(got).to eq(want) }
      end
    end
  end
end
