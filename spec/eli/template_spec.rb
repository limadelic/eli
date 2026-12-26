RSpec.describe Eli::Template do
  subject(:template) { described_class.new('moon') }

  let(:base) { { 'mark' => '-', 'max' => 7 } }

  let(:shape) do
    {
      'file' => :text,
      'bullets' => { 'mark' => :text, 'max' => :number },
      'regions' => {
        'Mars' => { 'required' => :bool },
        'Moon' => { 'bullets' => { 'max' => :number } },
        'Sol' => {}
      }
    }
  end

  let(:text) do
    <<~YAML
      file: ~/moon.md
      bullets:
        mark: "-"
        max: 7
      regions:
        Mars:
          required: true
        Moon:
          bullets:
            max: 20
        Sol:
    YAML
  end

  before do
    stub(Eli::Utf8).read { text }
    stub(Eli::Checks).keys { shape }
  end

  describe '#file' do
    it 'gives the file of the template' do
      expect(template.file).to eq('~/moon.md')
    end
  end

  describe '#limit' do
    it 'overrides a limit key for its region' do
      expect(template.limit('Moon', 'bullets', base))
        .to eq('mark' => '-', 'max' => 20)
    end

    it 'matches a region name without case' do
      expect(template.limit('MOON', 'bullets', base))
        .to eq('mark' => '-', 'max' => 20)
    end

    it 'keeps the file limits for a region with no override' do
      expect(template.limit('Sol', 'bullets', base)).to eq(base)
    end

    it 'keeps the file limits for no region name' do
      expect(template.limit(nil, 'bullets', base)).to eq(base)
    end
  end

  describe 'a user section' do
    let(:user) { { 'bullets' => { 'maxx' => 9 } } }

    it 'raises for a key that is not a limit' do
      expect { described_class.new('moon', Eli::Checks, user) }
        .to raise_error(Eli::Error, '.eli.yml moon.bullets.maxx: unknown key')
    end
  end
end
