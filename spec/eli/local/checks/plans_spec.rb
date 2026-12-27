RSpec.describe Eli::Local::Checks::Plans do
  subject(:found) do
    described_class.new(nil, kind, file).hits(rows)
      .map { |hit| [hit.line, hit.text] }
  end

  let(:texts) { found.map(&:last) }

  let(:kind) { 'fork' }
  let(:file) { '/mars/CLAUDE.local.moon.md' }
  let(:riley) { Object.new }
  let(:plans) { Object.new }
  let(:rows) { [riley, plans] }
  let(:owner) { '## Riley' }
  let(:riley_text) { '- ship: it' }
  let(:plan) { "- cut: #{rest}" }
  let(:rest) { raw }
  let(:raw) { 'plans/moon/cut.md' }
  let(:clean_to) { raw }
  let(:full) { '/mars/plans/moon/cut.md' }
  let(:there) { true }
  let(:want) { [] }

  before do
    stub(riley).owner { owner }
    stub(riley).text { riley_text }
    stub(riley).line { 2 }
    stub(plans).owner { '## Plans' }
    stub(plans).text { plan }
    stub(plans).line { 4 }
    stub(Eli::Disk).expand('~') { '/home' }
    stub(Eli::Disk).clean(raw) { clean_to }
    stub(Eli::Disk).file?(full) { there }
  end

  context 'when the file is not a fork' do
    let(:kind) { 'core' }

    it 'gives no fault outside a fork' do
      expect(texts).to eq([])
    end
  end

  context 'when a riley key has no plan' do
    let(:riley_text) { '- ship: [cut] now' }
    let(:plan) { '' }

    it 'flags the key with no plan' do
      expect(texts).to eq(['[cut] has no plan'])
    end
  end

  context 'when a riley key has a plan' do
    let(:riley_text) { '- "Cut [cut]."' }

    it 'leaves a mark with a plan file' do
      expect(texts).to eq([])
    end
  end

  context 'when a todo row has a checkbox' do
    let(:owner) { '## Todo' }
    let(:riley_text) { '- [x] ship: it' }
    let(:plan) { '' }

    it 'leaves a checkbox in the todo' do
      expect(texts).to eq([])
    end
  end

  context 'when a todo row has a link' do
    let(:owner) { '## Todo' }
    let(:riley_text) { '- read: [cut](https://x.y/cut)' }
    let(:plan) { '' }

    it 'leaves a link in the todo' do
      expect(texts).to eq([])
    end
  end

  context 'when the local is in a folder of the home' do
    let(:file) { '/home/mars/CLAUDE.local.moon.md' }
    let(:raw) { '~/mars/plans/moon/cut.md' }
    let(:full) { '/home/mars/plans/moon/cut.md' }

    it 'reads a ~/ plan path from the home' do
      expect(texts).to eq([])
    end
  end

  context 'when the fork name has dots' do
    let(:file) { '/mars/CLAUDE.local.a.b.md' }
    let(:raw) { 'plans/a.b/cut.md' }
    let(:full) { '/mars/plans/a.b/cut.md' }

    it 'keeps the plans folder of a dotted fork name' do
      expect(texts).to eq([])
    end
  end

  context 'when a plan is only in the folder where you stand' do
    let(:there) { false }
    let(:want) { ['cut has no file plans/moon/cut.md'] }

    before { stub(Eli::Disk).file?(raw) { true } }

    it 'gives the exact fault' do
      expect(texts).to eq(want)
    end
  end

  context 'with a fork plan that is not in its folder' do
    let(:riley_text) { '- note: [mars] x' }
    let(:plan) { '- mars: moon/sol.md' }
    let(:raw) { 'moon/sol.md' }
    let(:full) { '/mars/moon/sol.md' }
    it 'gives the line and the text' do
      expect(found).to eq([[4, 'mars is not in plans/moon/']])
    end
  end

  context 'with a fork plan whose file is missing' do
    let(:riley_text) { '- note: [mars] x' }
    let(:plan) { '- mars: plans/moon/mars.md' }
    let(:raw) { 'plans/moon/mars.md' }
    let(:full) { '/mars/plans/moon/mars.md' }
    let(:there) { false }

    it 'gives the line and the text' do
      expect(found).to eq([[4, 'mars has no file plans/moon/mars.md']])
    end
  end

  context 'with a used key that has no plan' do
    let(:riley_text) { '- note: [sol] x' }
    let(:plan) { '- mars: plans/moon/mars.md' }
    let(:raw) { 'plans/moon/mars.md' }
    let(:full) { '/mars/plans/moon/mars.md' }
    let(:there) { false }

    let(:pairs) do
      [[2, '[sol] has no plan'], [4, 'mars has no file plans/moon/mars.md']]
    end

    it 'gives the line and the text of each fault' do
      expect(found).to eq(pairs)
    end
  end

  table = {
    'keeps the slash of a folder' => {
      raw: 'plans/moon/', clean_to: 'plans/moon', full: '/mars/plans/moon/',
      there: false, want: ['cut has no file plans/moon/']
    },
    'keeps the slash of a file' => {
      raw: 'plans/moon/ok.md/', clean_to: 'plans/moon/ok.md',
      full: '/mars/plans/moon/ok.md/', there: false,
      want: ['cut has no file plans/moon/ok.md/']
    },
    'flags a path that climbs out' => {
      raw: 'plans/moon/../sol/cut.md', clean_to: 'plans/sol/cut.md',
      full: '/mars/plans/sol/cut.md', want: ['cut is not in plans/moon/']
    },
    'flags a relative path out to a file' => {
      raw: 'plans/moon/../../x.md', clean_to: 'x.md', full: '/mars/x.md',
      want: ['cut is not in plans/moon/']
    },
    'flags a full path out to a file' => {
      raw: '/mars/plans/moon/../../x.md', clean_to: '/x.md', full: '/x.md',
      want: ['cut is not in plans/moon/']
    },
    'flags a ~/ path out to a file' => {
      raw: '~/mars/plans/moon/../../x.md', clean_to: '~/mars/x.md',
      full: '/home/mars/x.md', want: ['cut is not in plans/moon/']
    },
    'flags a home plan in another folder' => {
      raw: '~/other/cut.md', full: '/home/other/cut.md',
      want: ['cut is not in plans/moon/']
    },
    'flags a home path out of home plans' => {
      raw: '~/.claude/plans/../x.md', clean_to: '~/.claude/x.md',
      full: '/home/.claude/x.md', want: ['cut is not in plans/moon/']
    },
    'keeps a .. that stays in the folder' => {
      raw: 'plans/moon/a/../cut.md', clean_to: 'plans/moon/cut.md'
    },
    'reads a home plan in the home plans' => {
      raw: '~/.claude/plans/cut.md', full: '/home/.claude/plans/cut.md'
    },
    'reads a full plan path as it is' => {
      raw: '/mars/plans/moon/cut.md'
    },
    'reads the path after a comma' => {
      rest: 'what it is, plans/moon/cut.md', clean_to: 'plans/moon/cut.md'
    },
    'reads the path after the last comma' => {
      rest: 'a, b, plans/moon/cut.md', clean_to: 'plans/moon/cut.md'
    },
    'reads a plan row with no comma' => {},
    'reads a path with a space after the comma' => {
      rest: 'what it is, plans/moon/my cut.md', raw: 'plans/moon/my cut.md',
      clean_to: 'plans/moon/my cut.md', full: '/mars/plans/moon/my cut.md'
    },
    'flags a plan missing beside the local' => {
      there: false, want: ['cut has no file plans/moon/cut.md']
    },
    'flags a home plan with no file' => {
      raw: '~/.claude/plans/gone.md', full: '/home/.claude/plans/gone.md',
      there: false, want: ['cut has no file ~/.claude/plans/gone.md']
    },
    'names the path after a comma when missing' => {
      rest: 'what it is, plans/moon/gone.md', raw: 'plans/moon/gone.md',
      clean_to: 'plans/moon/gone.md',
      full: '/mars/plans/moon/gone.md', there: false,
      want: ['cut has no file plans/moon/gone.md']
    },
    'gives a fault for a null byte' => {
      raw: "plans/moon/a\0b.md", full: "/mars/plans/moon/a\0b.md",
      there: false, want: ["cut has no file plans/moon/a\0b.md"]
    }
  }

  table.each do |name, row|
    context name do
      row.each { |key, value| let(key) { value } }

      it 'gives the exact fault or none' do
        expect(texts).to eq(want)
      end
    end
  end
end
