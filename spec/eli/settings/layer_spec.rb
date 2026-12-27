require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Layer do
  subject(:layer) { described_class.new(path, cwd, home) }

  let(:path) { Object.new }
  let(:file) { '/proj/.eli.yml' }
  let(:cwd) { '/proj' }
  let(:home) { '/home' }
  let(:links) { {} }
  let(:readable) { true }

  before do
    stub(path).to_path { file }
    stub(Eli::Disk).readable? { readable }
    stub(Eli::Disk).real { |item| Pathname(resolve(item.to_s)) }
  end

  def resolve(text)
    links.inject(text) do |out, (from, to)|
      out.start_with?(from) ? to + out.delete_prefix(from) : out
    end
  end

  def read_of(text)
    stub(File).binread { text }
    described_class.new(path, cwd, home)
  end

  def tag(name) = ".eli.yml has a tag #{name}, eli takes no tags"

  def not_map = '.eli.yml is not a map'

  def dated = "step: 2024-01-01\n"

  def bang = "a: '!foo'\nb: x!y\nc: \"!bar\"\n"

  shared_examples 'a label' do
    it 'names it' do
      expect(described_class.label(path, cwd, home)).to eq(expected)
    end
  end

  context 'with a linked home' do
    it_behaves_like 'a label'
    let(:file) { '/home/proj/.eli.yml' }
    let(:cwd) { '/link/proj/sub' }
    let(:home) { '/link' }
    let(:links) { { '/link' => '/home' } }
    let(:expected) { '~/proj/.eli.yml' }
  end

  context 'with a path outside home' do
    it_behaves_like 'a label'
    let(:file) { '/outside/.eli.yml' }
    let(:cwd) { '/outside/sub' }
    let(:expected) { '/outside/.eli.yml' }
  end

  context 'with a linked cwd file' do
    it_behaves_like 'a label'
    let(:file) { '/home/proj/.eli.yml' }
    let(:cwd) { '/link/proj' }
    let(:links) { { '/link' => '/home' } }
    let(:expected) { '.eli.yml' }
  end

  context 'with a linked home file' do
    it_behaves_like 'a label'
    let(:file) { '/link/.claude/.eli.yml' }
    let(:links) { { '/link' => '/home' } }
    let(:expected) { '~/.claude/.eli.yml' }
  end

  context 'with a file above cwd under home' do
    it_behaves_like 'a label'
    let(:file) { '/home/proj/.eli.yml' }
    let(:cwd) { '/home/proj/sub' }
    let(:expected) { '~/proj/.eli.yml' }
  end

  context 'with a map' do
    let(:result) { read_of("bullet: '*'\n") }

    it 'reads a map' do
      expect([result.ok?, result.map]).to eq([true, { 'bullet' => '*' }])
    end
  end

  context 'with an empty file' do
    let(:result) { read_of('') }

    it 'reads an empty file as an empty map' do
      expect([result.ok?, result.note, result.map]).to eq([true, nil, {}])
    end
  end

  it 'says a list is not a map' do
    expect(read_of("- one\n").note).to eq('.eli.yml is not a map')
  end

  context 'with plain text' do
    let(:result) { read_of("sol\n") }

    it('says it is not a map') { expect(result.note).to eq(not_map) }
  end

  it 'says a config that does not parse does not parse' do
    expect(read_of("a: [\n").note).to eq('.eli.yml does not parse')
  end

  it 'says a key written two times does not parse' do
    expect(read_of("sections: 2\nsections: 3\n").note)
      .to eq('.eli.yml does not parse')
  end

  %w[off no yes on].each do |word|
    it "reads #{word} without quotes as text" do
      expect(read_of("sections: #{word}\n").map).to eq('sections' => word)
    end
  end

  it 'reads branches no and off as text' do
    expect(read_of("branches: [no, off]\n").map)
      .to eq('branches' => %w[no off])
  end

  context 'with a yaml date' do
    let(:result) { read_of(dated) }

    it 'reads a yaml date as its text' do
      expect([result.ok?, result.map])
        .to eq([true, { 'step' => '2024-01-01' }])
    end
  end

  it 'says a file that is UTF-16' do
    expect(read_of("\uFEFFa: 1\n".encode('UTF-16LE').b).note)
      .to eq('.eli.yml is not UTF-8')
  end

  context 'when the file cannot be read' do
    let(:readable) { false }

    it 'says it cannot be read' do
      expect(layer.note).to eq('.eli.yml cannot be read')
    end
  end

  it 'names a yaml tag as written, with no ruby object made' do
    expect(read_of("sections: !!binary /w==\n").notes)
      .to eq([tag('!!binary')])
  end

  it 'names each tag in the order of the file' do
    expect(read_of("x: !foo 1\ny: !ruby/object:Object {}\n").notes)
      .to eq([tag('!foo'), tag('!ruby/object:Object')])
  end

  it 'names a tag on a top map' do
    expect(read_of("!!map\na: 1\n").note).to eq(tag('!!map'))
  end

  it 'names a tag on a key' do
    expect(read_of("!foo a: 1\n").note).to eq(tag('!foo'))
  end

  it 'names a tag on a value' do
    expect(read_of("b: !!seq [c]\n").note).to eq(tag('!!seq'))
  end

  it 'names a tag on a list item' do
    expect(read_of("- !!str c\n").note).to eq(tag('!!str'))
  end

  it 'names only the tags of a file with a tag and a key written two times' do
    expect(read_of("sections: !!binary /w==\nsections: 3\n").notes)
      .to eq([tag('!!binary')])
  end

  it 'says a file that does not parse does not parse, tag or not' do
    expect(read_of("x: !foo [\n").note).to eq('.eli.yml does not parse')
  end

  context 'with a bang in quotes or inside a word' do
    let(:result) { read_of(bang) }

    it 'reads a bang in quotes or inside a word as text' do
      expect([result.ok?, result.map])
        .to eq([true, { 'a' => '!foo', 'b' => 'x!y', 'c' => '!bar' }])
    end
  end

  context 'when the global config cannot be read' do
    let(:file) { '/home/.claude/.eli.yml' }
    let(:readable) { false }

    it 'names it by its home path' do
      expect(layer.note).to eq('~/.claude/.eli.yml cannot be read')
    end
  end

  it 'skips a pattern name whose entry is not a map' do
    expect(read_of("patterns:\n  duo: 5\n  trio:\n    claude: X\n").patterns)
      .to eq('trio' => { 'claude' => 'X' })
  end

  it 'gives no patterns for a patterns block that is not a map' do
    expect(read_of("patterns: 5\n").patterns).to eq({})
  end

  context 'when checking a path' do
    let(:item) { Pathname('/proj/.eli.yml') }
    let(:disk) { { file: false, link: false, exist: false } }
    let(:present) { described_class.present?(item) }

    before do
      stub(Eli::Disk).file? { disk[:file] }
      stub(Eli::Disk).symlink? { disk[:link] }
      stub(Eli::Disk).exist? { disk[:exist] }
    end

    context 'with a file' do
      let(:disk) { { file: true, link: false, exist: true } }

      it('takes it') { expect(present).to be true }
    end

    context 'with a folder or a pipe' do
      let(:disk) { { file: false, link: false, exist: true } }

      it('skips it') { expect(present).to be false }
    end

    context 'with a link to nothing or to itself' do
      let(:disk) { { file: false, link: true, exist: false } }

      it('takes it') { expect(present).to be true }
    end

    context 'with a link to a folder' do
      let(:disk) { { file: false, link: true, exist: true } }

      it('skips it') { expect(present).to be false }
    end

    context 'with no path' do
      it('skips it') { expect(present).to be false }
    end
  end
end
