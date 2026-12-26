require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/unit_spec'

RSpec.describe RuboCop::Cop::Eli::UnitSpec do
  include RuboCop::RSpec::ExpectOffense

  let(:config) { RuboCop::Config.new('Eli/UnitSpec' => {}) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(thing)
    format('A spec is a unit test; %s needs a cuke.', thing)
  end

  it 'finds a temp folder' do
    expect(found('Dir.mktmpdir')).to eq([msg('Dir.mktmpdir')])
  end

  it 'finds a write to disk' do
    expect(found('File.write(mars)')).to eq([msg('File.write(mars)')])
  end

  it 'finds a write to disk behind two colons' do
    expect(found('::File.write(mars)')).to eq([msg('::File.write(mars)')])
  end

  it 'finds a read from disk' do
    expect(found('File.read(mars)')).to eq([msg('File.read(mars)')])
  end

  it 'finds FileUtils' do
    expect(found('FileUtils.mkdir(mars)')).to eq([msg('FileUtils')])
  end

  it 'finds Tempfile' do
    expect(found('Tempfile.new(mars)')).to eq([msg('Tempfile')])
  end

  it 'finds Open3' do
    expect(found('Open3.capture2(mars)')).to eq([msg('Open3')])
  end

  it 'accepts a stubbed system class' do
    expect(found("stub(Open3).capture3('git', 'status') { mars }")).to eq([])
    expect(found('stub!(Open3).capture3(mars)')).to eq([])
  end

  it 'accepts a mocked or forbidden system class' do
    expect(found('mock(Open3).capture3(mars)')).to eq([])
    expect(found('mock!(Open3).capture3(mars)')).to eq([])
    expect(found('dont_allow(Open3)')).to eq([])
  end

  it 'finds a system class that is allowed or proxied' do
    expect(found('allow(Open3)')).to eq([msg('Open3')])
    expect(found('stub.proxy(Open3)')).to eq([msg('Open3')])
  end

  it 'finds a real use inside the block of a stub' do
    expect(found('stub(mars).y { File.read(sol) }'))
      .to eq([msg('File.read(sol)')])
    expect(found('stub(mars).y { Open3.capture2(sol) }')).to eq([msg('Open3')])
  end

  it 'finds a real call inside the block of a stub of the same class' do
    expect(found('stub(Open3) { Open3.capture3(mars) }')).to eq([msg('Open3')])
  end

  it 'finds Pathname' do
    expect(found('Pathname.new(mars)')).to eq([msg('Pathname')])
  end

  it 'finds PTY with colons in front' do
    expect(found('::PTY.spawn(mars)')).to eq([msg('::PTY')])
  end

  it 'finds a require of tmpdir' do
    expect(found("require 'tmpdir'")).to eq([msg("require 'tmpdir'")])
  end

  it 'finds a require of pty and pathname' do
    expect(found("require 'pty'\nrequire 'pathname'"))
      .to eq([msg("require 'pty'"), msg("require 'pathname'")])
  end

  it 'finds system with no receiver' do
    expect(found('system(mars)')).to eq([msg('system(mars)')])
  end

  it 'finds Kernel.system' do
    expect(found('Kernel.system(mars)')).to eq([msg('Kernel.system(mars)')])
  end

  it 'finds Process.spawn' do
    expect(found('Process.spawn(mars)')).to eq([msg('Process.spawn(mars)')])
  end

  it 'finds backticks' do
    expect(found('`ls`')).to eq([msg('`ls`')])
  end

  it 'finds %x' do
    expect(found('%x(ls)')).to eq([msg('%x(ls)')])
  end

  it 'accepts File.join and File.basename' do
    expect(found('File.join(mars, sol)')).to eq([])
    expect(found('File.basename(mars)')).to eq([])
  end

  it 'finds load_file in a spec' do
    expect(found('YAML.load_file(mars)')).to eq([msg('YAML.load_file(mars)')])
  end

  it 'accepts File as an argument' do
    expect(found('allow(File).to receive(:read)')).to eq([])
  end

  it 'accepts system on another object' do
    expect(found('dude.system(mars)')).to eq([])
  end

  it 'accepts a helper named fork' do
    expect(found('fork(mars)')).to eq([])
  end
end
