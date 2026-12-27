RSpec.describe Eli::Local::Checks::Plan::Steps do
  subject(:check) { described_class.new(nil) }

  let(:rules) { Object.new }
  let(:flag) { [[2, 'plan/steps', 'a step is a checkbox, use "- [ ] "']] }

  before do
    stub(Eli::Local::Checks::Plan::Outline).new('plan') { rules }
    stub(rules).boxed { ['## Steps'] }
  end

  def row(text, owner: '## Steps')
    object = Object.new
    { line: 2, text:, owner:, ruled?: text.start_with?('- ') }
      .each { |name, value| stub(object, name).returns(value) }
    object
  end

  def found(text, owner: '## Steps')
    check.hits([row(text, owner:)]).map { |hit| [hit.line, hit.id, hit.text] }
  end

  it('leaves an open box') { expect(found('- [ ] cut')).to eq([]) }

  it('leaves a done box') { expect(found('- [x] cut')).to eq([]) }

  it('flags no box') { expect(found('- cut')).to eq(flag) }

  it('flags a capital X') { expect(found('- [X] cut')).to eq(flag) }

  it('flags a box with no space') { expect(found('- [] cut')).to eq(flag) }

  it('flags a box with no text') { expect(found('- [ ]')).to eq(flag) }

  it('leaves a row of another section') do
    expect(found('- cut', owner: '## Why')).to eq([])
  end

  it('leaves a row that is no bullet') { expect(found('moon')).to eq([]) }
end
