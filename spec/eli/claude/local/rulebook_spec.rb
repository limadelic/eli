module Eli
  RSpec.describe Claude::Local::Rulebook do
    subject(:rulebook) { described_class.new(argv) }

    let(:argv) { [] }
    let(:out) { [] }
    let(:code) { rulebook.code }
    let(:text) { code.then { out.map { |line| "#{line}\n" }.join } }
    let(:shape) { [code, text.lines.size] }

    before { stub(described_class::Terminal).say { |line| out << line } }

    context 'with core' do
      let(:argv) { %w[core] }

      it('prints the core rules and returns 0') { expect(shape).to eq([0, 14]) }
    end

    context 'with fork' do
      let(:argv) { %w[fork] }

      it('prints the fork rules and returns 0') { expect(shape).to eq([0, 14]) }
    end

    context 'with local' do
      let(:argv) { %w[local] }
      let(:role) { '- Only an idol or core local has a role line' }
      let(:list) do
        <<~TEXT
          - Each ruling is one line: "- <key>: <clean words>".
          - A line in a list section is an item.
          - A key is 1 to 3 words.
          - A row in Locals or Todo or Plans or Cards or Rules has 200 characters or fewer.
          - A ruling has no date.
          - A ruling does not say "the human".
          - A ruling has no swearing.
          - A key is used one time in its section. A new ruling with that key replaces the old one.
          - Locals, Todo, Plans and Cards have 10 rows or fewer. Rules has 50 rows or fewer.
          - A core: "## Locals" for its forks, then "## Riley", "## Todo" and "## Rules".
          - A fork: "## Riley", then "## Todo" and "## Rules".
          - Each section is used one time.
          - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
          - Only an idol or core local has a role line, and it must have one (eli local role).
          - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        TEXT
      end

      it('prints the local rules with the role line') do
        expect([code, text]).to match([0, include(role)])
      end

      it('prints the whole local list line for line') do
        expect([code, text]).to eq([0, list])
      end
    end

    context 'with core, a mars and a moon' do
      let(:argv) { %w[core mars moon] }

      it('ignores the words after the name') { expect(shape).to eq([0, 14]) }
    end

    context 'with no list name' do
      let(:raised) do
        code
      rescue Output::Error => e
        e.message
      end

      let(:give) { ['give a rules list, core, fork or local', []] }

      it('raises the list names to give') { expect([raised, out]).to eq(give) }
    end

    context 'with an unknown list' do
      let(:argv) { %w[moon] }
      let(:unknown) { 'unknown rules list moon, use core, fork or local' }
      let(:raised) do
        code
      rescue Output::Error => e
        e.message
      end

      it('raises an unknown list name') do
        expect([raised, out]).to eq([unknown, []])
      end
    end
  end
end
