RSpec.describe Eli::Local::Scan do
  def hits(text, file = 'CLAUDE.local.md', mode: nil)
    described_class.new(text, file:, mode:).hits.map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  def fork(text, mode: nil)
    hits(text, 'CLAUDE.local.moon.md', mode:)
  end

  def row(line, id, text) = [line, id, text]

  def gig(line)
    text = 'needs a gig line, add "- gig: <words>" to "## Rules"'
    row(line, 'local/gig', text)
  end

  it 'flags a role line in a fork' do
    expect(fork("## Riley\n- role: idol\n"))
      .to eq(
        [[2, 'local/role', 'a role line needs eli local role']]
      )
  end

  it 'flags a role line in a core' do
    expect(hits("## Rules\n- role: core\n"))
      .to eq(
        [[2, 'local/role', 'a role line needs eli local role']]
      )
  end

  it 'flags a role line in a core in gig mode' do
    expect(hits("## Rules\n- role: core\n- gig: solo\n", mode: 'gig'))
      .to eq(
        [[2, 'local/role', 'a role line needs eli local role']]
      )
  end

  it 'needs a role line in role mode' do
    text = "## Rules\n- mars: moon\n"
    msg = 'needs a role line, add "- role: <words>" to "## Rules"'
    expect(hits(text, mode: 'role')).to eq([row(1, 'local/role', msg)])
  end

  it 'leaves a core with a role line in role mode' do
    expect(hits("## Rules\n- role: core\n", mode: 'role')).to eq([])
  end

  it 'leaves an idol with a role line in role mode' do
    expect(hits("## Rules\n- role: idol\n", mode: 'role')).to eq([])
  end

  it 'leaves a heading-only core in gig mode' do
    expect(hits("# mars\n", mode: 'gig')).to eq([])
  end

  it 'leaves a heading and blank lines in gig mode' do
    expect(hits("# mars\n\n\n", mode: 'gig')).to eq([])
  end

  it 'leaves a heading-only core in role mode' do
    expect(hits("# mars\n", mode: 'role')).to eq([])
  end

  it 'needs a gig line when a heading has content in gig mode' do
    expect(hits("# mars\nmoon main lane\n", mode: 'gig')).to eq([gig(1)])
  end

  it 'flags a gig line in a fork' do
    expect(fork("## Riley\n- gig: sol\n"))
      .to eq(
        [[2, 'local/gig', 'a fork has no gig']]
      )
  end

  it 'needs a gig line in a core in gig mode' do
    expect(hits("## Rules\n- mars: moon\n", mode: 'gig')).to eq([gig(1)])
  end

  it 'leaves a core gig line alone outside gig mode' do
    expect(hits("## Rules\n- gig: sol\n")).to eq([])
  end

  it 'flags a fork gig line in gig mode' do
    expect(fork("## Riley\n- gig: sol\n", mode: 'gig'))
      .to eq(
        [[2, 'local/gig', 'a fork has no gig']]
      )
  end

  it 'leaves a solo gig line in gig mode' do
    text = "## Rules\n- gig: solo\n- moon: main lane\n"

    expect(hits(text, mode: 'gig')).to eq([])
  end

  it 'runs the normal rules in gig mode' do
    text = "# Locals\n\n- main lane here\n"
    msg = '"# Locals" is not a section, use "## Locals"'
    shape = row(1, 'local/shape', msg)
    keyed = row(3, 'local/keyed', 'must be "- <key>: <words>"')
    expect(hits(text, mode: 'gig')).to eq([gig(1), shape, keyed])
  end

  context 'with a locals heading in role mode' do
    let(:text) { "# Locals\n\n- main lane here\n" }
    let(:role) { 'needs a role line, add "- role: <words>" to "## Rules"' }
    let(:expected) do
      [
        row(1, 'local/role', role),
        row(1, 'local/shape', '"# Locals" is not a section, use "## Locals"'),
        row(3, 'local/keyed', 'must be "- <key>: <words>"')
      ]
    end

    it 'runs the normal rules in role mode' do
      expect(hits(text, mode: 'role')).to eq(expected)
    end
  end

  it 'leaves a fork with no gig line' do
    expect(fork("## Riley\n- moon: main lane\n")).to eq([])
  end

  it 'leaves a fork with no gig line in gig mode' do
    expect(fork("## Riley\n- moon: main lane\n", mode: 'gig')).to eq([])
  end

  it 'flags a locals row that is not a path' do
    expect(hits("## Locals\n- mars: moon\n"))
      .to eq(
        [[2, 'local/index', 'must be the full path of an .md file']]
      )
  end

  it 'flags a locals row with no colon' do
    expect(hits("## Locals\n- mars moon\n"))
      .to eq(
        [[2, 'local/index', 'row must be "- <fork name>: <abs path>"']]
      )
  end

  it 'leaves a locals row with an absolute md path' do
    expect(hits("## Locals\n- mars: /moon/sol.md\n")).to eq([])
  end

  it 'leaves a locals row with a fork mark' do
    expect(hits("## Locals\n- moon ⑂ pluto: /moon/pluto.md\n")).to eq([])
  end

  it 'leaves a locals row whose path does not exist' do
    expect(hits("## Locals\n- moon: /moon/missing.md\n")).to eq([])
  end

  it 'flags a fork plan that is not in its folder' do
    expect(fork("## Riley\n- note: [mars] x\n## Plans\n- mars: moon/sol.md\n"))
      .to eq(
        [[4, 'local/plans', 'mars is not in plans/moon/']]
      )
  end

  it 'flags a fork plan whose file is missing' do
    text = "## Riley\n- note: [mars] x\n## Plans\n- mars: plans/moon/mars.md\n"
    miss = row(4, 'local/plans', 'mars has no file plans/moon/mars.md')
    expect(fork(text)).to eq([miss])
  end

  it 'flags a used key with no plan' do
    text = "## Riley\n- note: [sol] x\n## Plans\n- mars: plans/moon/mars.md\n"
    nokey = row(2, 'local/plans', '[sol] has no plan')
    nofile = row(4, 'local/plans', 'mars has no file plans/moon/mars.md')
    expect(fork(text)).to eq([nokey, nofile])
  end
end
