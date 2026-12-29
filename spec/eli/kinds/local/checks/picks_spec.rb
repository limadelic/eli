module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Picks do
          subject(:all) do
            described_class.new(rules, kind, file, text, mode).all
          end

          let(:rules) { Object.new }
          let(:text) { '## Rules' }
          let(:file) { nil }
          let(:kind) { 'core' }
          let(:mode) { nil }
          let(:check) { Object.new }
          let(:need) { Object.new }
          let(:plan) { Object.new }

          before { stub(Swear).new(rules, kind, file) { check } }

          it('includes shape') { expect(all.map(&:class)).to include(Shape) }

          context 'with a fork kind' do
            let(:file) { 'CLAUDE.local.mars.md' }
            let(:kind) { 'fork' }

            it('gives swear the fork kind') { expect(all).to include(check) }
          end

          context 'in role mode' do
            let(:mode) { 'role' }

            before do
              dont_allow(Role).new
              mock(Need).new('role') { need }
            end

            let(:kinds) { { Swear => Object } }
            let(:expected) { (CHECKS - [Role]).map { |c| kinds.fetch(c, c) } }
            let(:rest) { all.reject { |one| one == need }.map(&:class) }

            it('swaps the role check for a need') do
              expect(all).to include(need)
            end
            it('keeps the other checks in order') do
              expect(rest).to eq(expected)
            end
          end

          context 'in gig mode of a core' do
            let(:mode) { 'gig' }
            let(:slot) { CHECKS.index(Gig) }
            let(:kinds) { { Swear => Object, Role => Object } }
            let(:expected) { (CHECKS - [Gig]).map { |c| kinds.fetch(c, c) } }
            let(:rest) { all.reject { |one| one == need }.map(&:class) }

            before do
              dont_allow(Gig).new
              mock(Need).new('gig') { need }
              mock(Role).new(rules, 'core', nil) { check }
            end

            it('swaps the gig slot') { expect(all.index(need)).to eq(slot) }
            it('keeps the other checks in order') do
              expect(rest).to eq(expected)
            end
          end

          context 'in gig mode of a fork' do
            let(:file) { 'CLAUDE.local.mars.md' }
            let(:kind) { 'fork' }
            let(:mode) { 'gig' }

            before { mock(Gig).new(rules, 'fork', file) { check } }

            it('keeps the gig check for a fork') do
              expect(all).to include(check)
            end
          end

          context 'with a plan kind' do
            let(:kind) { 'plan' }

            before do
              dont_allow(Shape).new
              mock(Plan::Picks).new(rules, 'plan', nil, text) { plan }
              stub(plan).all { [check] }
            end

            it('gives the plan checks') { expect(all).to eq([check]) }
          end
        end
      end
    end
  end
end
