RSpec.describe Eli::Local::Checks::Plan::Linelen do
  subject(:check) { described_class.new(nil) }

  let(:rules) { Object.new }
  let(:flag) { [[2, 'plan/bullets', 'over 200 characters, cut 1']] }

  before do
    stub(Eli::Local::Checks::Plan::Outline).new('plan') { rules }
    stub(rules).bulleted { { '## Why' => { 'chars' => 200 } } }
  end

  def row(size)
    object = Object.new
    { line: 2, owner: '## Why', size:, ruled?: true }
      .each { |name, value| stub(object, name).returns(value) }
    object
  end

  def found(size)
    check.hits([row(size)]).map { |hit| [hit.line, hit.id, hit.text] }
  end

  it('leaves 200 characters') { expect(found(200)).to eq([]) }

  it('flags 201 characters') { expect(found(201)).to eq(flag) }
end
