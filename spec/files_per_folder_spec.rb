require 'rubocop'
require 'rubocop/rspec/support'
require 'fileutils'
require 'tmpdir'
require_relative '../cops/files_per_folder'

RSpec.describe RuboCop::Cop::Eli::FilesPerFolder do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) do
    {
      'Roots' => %w[lib spec features cops],
      'Skip' => ['lib', 'features/support/fixtures*'],
      'Min' => 3,
      'Max' => 15
    }
  end
  let(:config) do
    RuboCop::Config.new({ 'Eli/FilesPerFolder' => cop_config }, '.rubocop.yml')
  end
  let(:cop) { described_class.new(config) }

  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
  end

  def make(folder, count, ext = '.rb')
    FileUtils.mkdir_p(folder)
    count.times { |i| FileUtils.touch(File.join(folder, "f#{i}#{ext}")) }
  end

  def offenses
    inspect_source('x = 1').map(&:message)
  end

  def line(folder, count)
    "#{folder} has #{count} files, 3 to 15 is right"
  end

  it 'flags a folder with 2 files' do
    make('lib/a', 2)
    expect(offenses).to eq([line('lib/a', 2)])
  end

  it 'flags a folder with 1 file in the singular' do
    make('lib/a', 1)
    expect(offenses).to eq(['lib/a has 1 file, 3 to 15 is right'])
  end

  it 'flags a folder with 16 files' do
    make('lib/a', 16)
    expect(offenses).to eq([line('lib/a', 16)])
  end

  it 'accepts folders with 3 and 15 files' do
    make('lib/a', 3)
    make('lib/b', 15)
    expect(offenses).to eq([])
  end

  it 'names each bad folder on its own line' do
    make('lib/a', 2)
    make('lib/b', 16)
    expect(offenses).to eq([[line('lib/a', 2), line('lib/b', 16)].join("\n")])
  end

  it 'flags a folder with only md files' do
    make('lib/mars', 2, '.md')
    expect(offenses).to eq([line('lib/mars', 2)])
  end

  it 'accepts a folder with 3 files of mixed kinds' do
    make('lib/moon', 1)
    make('lib/moon', 1, '.md')
    make('lib/moon', 1, '.js')
    expect(offenses).to eq([])
  end

  it 'accepts a folder with only subfolders' do
    make('lib/a/b', 3)
    expect(offenses).to eq([])
  end

  it 'flags a root with 2 files' do
    make('spec', 2)
    expect(offenses).to eq([line('spec', 2)])
  end

  it 'flags a root cops with 2 files' do
    make('cops', 2)
    expect(offenses).to eq([line('cops', 2)])
  end

  it 'passes a skipped root but checks its subfolders' do
    make('lib', 2)
    make('lib/a', 2)
    expect(offenses).to eq([line('lib/a', 2)])
  end

  it 'skips every folder below a pattern with a star' do
    make('features/support/fixtures/a', 20)
    make('features/support/fixtures/a/b', 20)
    expect(offenses).to eq([])
  end

  context 'with Files' do
    let(:cop_config) { super().merge('Files' => ['*.rb']) }

    it 'counts only the files of the listed globs' do
      make('lib/a', 3)
      make('lib/a', 13, '.md')
      expect(offenses).to eq([])
    end
  end

  it 'changes the checksum when a file is added' do
    make('lib/a', 3)
    before = described_class.new(config).external_dependency_checksum
    make('lib/a', 1, '.feature')
    after = described_class.new(config).external_dependency_checksum
    expect(after).not_to eq(before)
  end
end
