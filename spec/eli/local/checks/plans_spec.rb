RSpec.describe Eli::Local::Checks::Plans do
  subject(:texts) do
    described_class.new(nil, kind, file).hits(rows).map(&:text)
  end

  let(:kind) { 'fork' }
  let(:file) { '/mars/CLAUDE.local.moon.md' }
  let(:riley) { Object.new }
  let(:plans) { Object.new }
  let(:rows) { [riley, plans] }
  let(:owner) { '## Riley' }
  let(:riley_text) { '- ship: it' }
  let(:rest) { raw }
  let(:plan) { "- cut: #{rest}" }
  let(:raw) { 'plans/moon/cut.md' }
  let(:clean_to) { raw }
  let(:full) { '/mars/plans/moon/cut.md' }
  let(:there) { true }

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

  table = [
    [
      'keeps the slash of a folder',
      'plans/moon/',
      'plans/moon/',
      'plans/moon',
      '/mars/plans/moon/',
      false,
      ['cut has no file plans/moon/']
    ],
    [
      'keeps the slash of a file',
      'plans/moon/ok.md/',
      'plans/moon/ok.md/',
      'plans/moon/ok.md',
      '/mars/plans/moon/ok.md/',
      false,
      ['cut has no file plans/moon/ok.md/']
    ],
    [
      'flags a path that climbs out',
      'plans/moon/../sol/cut.md',
      'plans/moon/../sol/cut.md',
      'plans/sol/cut.md',
      '/mars/plans/sol/cut.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'flags a relative path out to a file',
      'plans/moon/../../x.md',
      'plans/moon/../../x.md',
      'x.md',
      '/mars/x.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'flags a full path out to a file',
      '/mars/plans/moon/../../x.md',
      '/mars/plans/moon/../../x.md',
      '/x.md',
      '/x.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'flags a ~/ path out to a file',
      '~/mars/plans/moon/../../x.md',
      '~/mars/plans/moon/../../x.md',
      '~/mars/x.md',
      '/home/mars/x.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'flags a home plan in another folder',
      '~/other/cut.md',
      '~/other/cut.md',
      '~/other/cut.md',
      '/home/other/cut.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'flags a home path out of home plans',
      '~/.claude/plans/../x.md',
      '~/.claude/plans/../x.md',
      '~/.claude/x.md',
      '/home/.claude/x.md',
      true,
      ['cut is not in plans/moon/']
    ],
    [
      'keeps a .. that stays in the folder',
      'plans/moon/a/../cut.md',
      'plans/moon/a/../cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'reads a home plan in the home plans',
      '~/.claude/plans/cut.md',
      '~/.claude/plans/cut.md',
      '~/.claude/plans/cut.md',
      '/home/.claude/plans/cut.md',
      true,
      []
    ],
    [
      'reads a full plan path as it is',
      '/mars/plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'reads the path after a comma',
      'what it is, plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'reads the path after the last comma',
      'a, b, plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'reads a plan row with no comma',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'reads a path with a space after the comma',
      'what it is, plans/moon/my cut.md',
      'plans/moon/my cut.md',
      'plans/moon/my cut.md',
      '/mars/plans/moon/my cut.md',
      true,
      []
    ],
    [
      'reads a plan beside the local',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      true,
      []
    ],
    [
      'flags a plan missing beside the local',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      false,
      ['cut has no file plans/moon/cut.md']
    ],
    [
      'flags a plan only in the folder where you stand',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      'plans/moon/cut.md',
      '/mars/plans/moon/cut.md',
      false,
      ['cut has no file plans/moon/cut.md']
    ],
    [
      'flags a home plan with no file',
      '~/.claude/plans/gone.md',
      '~/.claude/plans/gone.md',
      '~/.claude/plans/gone.md',
      '/home/.claude/plans/gone.md',
      false,
      ['cut has no file ~/.claude/plans/gone.md']
    ],
    [
      'names the path after a comma when missing',
      'what it is, plans/moon/gone.md',
      'plans/moon/gone.md',
      'plans/moon/gone.md',
      '/mars/plans/moon/gone.md',
      false,
      ['cut has no file plans/moon/gone.md']
    ],
    [
      'gives a fault for a null byte',
      "plans/moon/a\0b.md",
      "plans/moon/a\0b.md",
      "plans/moon/a\0b.md",
      "/mars/plans/moon/a\0b.md",
      false,
      ["cut has no file plans/moon/a\0b.md"]
    ],
    [
      'flags a name too long to stat',
      "plans/moon/#{'a' * 300}.md",
      "plans/moon/#{'a' * 300}.md",
      "plans/moon/#{'a' * 300}.md",
      "/mars/plans/moon/#{'a' * 300}.md",
      false,
      ["cut has no file plans/moon/#{'a' * 300}.md"]
    ]
  ]

  table.each do |name, rest_in, raw_in, clean_in, full_in, there_in, want|
    context name do
      let(:rest) { rest_in }
      let(:raw) { raw_in }
      let(:clean_to) { clean_in }
      let(:full) { full_in }
      let(:there) { there_in }

      it 'gives the exact fault or none' do
        expect(texts).to eq(want)
      end
    end
  end
end
