RSpec.describe Eli::Local::Checks::Row::Linelen do
  it 'states the shipped limit of todo and rules' do
    expect(described_class.rule(Eli::Local::Rules.new)).to eq(
      '- A row in Todo or Rules has 200 characters or fewer.'
    )
  end

  it 'states each limit when todo and rules differ' do
    user = { 'sections' => { 'Todo' => { 'bullets' => { 'chars' => 150 } } } }
    template = Eli::Template.new('local', Eli::Local::Rules, user)
    rules = Eli::Local::Rules.new(template)

    expect(described_class.rule(rules)).to eq(
      '- A row in Todo has 150 characters or fewer. ' \
      'A row in Rules has 200 characters or fewer.'
    )
  end
end
