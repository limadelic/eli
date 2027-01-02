module Eli
  module Config
    RSpec.describe Disk do
      let(:cleaned) { described_class.clean('plans/moon/../cut.md') }

      it 'cleans a path with .. in it' do
        expect(cleaned).to eq('plans/cut.md')
      end

      it 'drops the trailing slash of a path' do
        expect(described_class.clean('plans/moon/')).to eq('plans/moon')
      end

      it 'joins the parts of a path with a slash' do
        expect(described_class.join('plans', 'moon')).to eq('plans/moon')
      end

      describe 'expand a relative path' do
        let(:name) { "ni\u00f1o/a.md" }

        before { stub(Dir).pwd { '/moon' } }

        it 'expands it against the cwd' do
          expect(described_class.expand(name)).to eq("/moon/#{name}")
        end
      end

      it 'joins parts with a NUL in them by a slash' do
        expect(described_class.join('moon', "/a\0b")).to eq("moon//a\0b")
      end

      it 'expands a path with a NUL as it is' do
        expect(described_class.expand("moon/a\0b")).to eq("moon/a\0b")
      end

      it 'expands a path against a base' do
        expect(described_class.expand('x', '/a')).to eq('/a/x')
      end

      it 'cleans a path with a NUL as it is' do
        expect(described_class.clean("moon/a\0/../b")).to eq("moon/a\0/../b")
      end

      it 'gives the basename of a path with a NUL as it is' do
        expect(described_class.basename("moon/a\0b")).to eq("moon/a\0b")
      end

      let(:dirname) { described_class.dirname("moon/a\0b/x.md") }

      it 'gives the dirname of a path with a NUL as it is' do
        expect(dirname).to eq("moon/a\0b/x.md")
      end

      it 'ascends a path with a NUL to nothing' do
        expect(described_class.ascend("moon/a\0b")).to eq([])
      end
    end
  end
end
