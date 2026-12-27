RSpec.describe Eli::Local::Checks::Row::Keylen do
  subject(:check) { described_class.new(rules) }

  let(:rules) { Object.new }
  let(:limit) { 3 }
  let(:want) { [] }
  let(:two) { [2, 'local/keylen', 'key has more than 2 words, use 2 or less'] }
  let(:flag) { [3, 'local/keylen', 'key has more than 3 words, use 3 or less'] }
  let(:three) { row(2, '- error exit code: no exit-code steps') }
  let(:four) { row(3, '- error exit code now: a') }
  let(:dated) { row(3, '- dec 21 2025 kld now x: keep it') }
  let(:long) { row(3, '- error exit code now and then: a') }
  let(:split) { row(2, '- error exit') }

  before { stub(rules).words { limit } }

  def row(line, text)
    found = Object.new
    { line:, text:, owner: '## Rules', ruled?: true }
      .each { |name, value| stub(found, name).returns(value) }
    found
  end

  def found(*rows)
    check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
  end

  it('leaves a key of three words') { expect(found(three)).to eq(want) }

  it('flags a key of four words') { expect(found(four)).to eq([flag]) }

  it('leaves a long key that has a date') { expect(found(dated)).to eq(want) }

  it('flags a long key with no date') { expect(found(long)).to eq([flag]) }

  it('leaves a key split by the line end') { expect(found(split)).to eq(want) }

  context 'with a limit of two words' do
    let(:limit) { 2 }

    it('reads the limit from rules') { expect(found(three)).to eq([two]) }
  end
end
