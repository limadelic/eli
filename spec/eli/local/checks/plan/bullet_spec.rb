RSpec.describe Eli::Local::Checks::Plan::Bullet do
  subject(:check) { described_class.new(nil) }

  let(:rules) { Object.new }
  let(:limits) { { '## Why' => { 'mark' => '-' } } }

  before do
    stub(Eli::Local::Checks::Plan::Outline).new('plan') { rules }
    stub(rules).bulleted { limits }
  end

  def row(mark, owner: '## Why')
    Eli::Local::Row.new(line: 4, owner:, mark:)
  end

  def found(list)
    check.hits(list).map { |hit| [hit.line, hit.id, hit.text] }
  end

  it('leaves a dash') { expect(found([row('-')])).to eq([]) }

  it('flags a star') do
    expect(found([row('*')])).to eq([[4, 'plan/bullets', 'bullet * must be -']])
  end

  it('leaves a star in a section with no limits') do
    expect(found([row('*', owner: '## Mars')])).to eq([])
  end
end
