require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/files_per_folder'

RSpec.describe RuboCop::Cop::Eli::FilesPerFolder do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Roots' => %w[lib spec features cops], 'Max' => 15 } }
  let(:config) do
    RuboCop::Config.new({ 'Eli/FilesPerFolder' => cop_config }, '.rubocop.yml')
  end
  let(:cop) { described_class.new(config) }
  let(:lib) { [] }
  let(:spec) { [] }
  let(:features) { [] }
  let(:cops) { [] }

  before do
    %w[lib spec features cops].each do |root|
      stub(Dir).glob('**/*', base: "./#{root}") { entries(send(root)) }
      stub(Dir).glob('**/*/', base: "./#{root}") { folders(send(root)) }
    end
  end

  def offenses
    inspect_source('x = 1').map(&:message)
  end

  def spots(source)
    inspect_source(source).map { |o| [o.line, o.column, o.column_length] }
  end

  def most(folder, count)
    "#{folder} has #{count} files, 15 is the most"
  end

  def checksum
    described_class.new(config).external_dependency_checksum
  end

  def grow
    stub(Dir).glob('**/*', base: './lib') { entries(lib + ['a/new.rb']) }
  end

  def files(folder, count, ext = '.rb')
    Array.new(count) { |i| [folder, "f#{i}#{ext}"].compact.join('/') }
  end

  def entries(paths)
    paths + dirs(paths)
  end

  def folders(paths)
    dirs(paths).map { |dir| "#{dir}/" }
  end

  def dirs(paths)
    paths.flat_map { |path| parents(path) }.uniq
  end

  def parents(path)
    dir = File.dirname(path)
    dir == '.' ? [] : [dir, *parents(dir)]
  end

  context 'with 15 files in lib/a' do
    let(:lib) { files('a', 15) }

    it 'accepts it' do
      expect(offenses).to eq([])
    end
  end

  context 'with 16 files in lib/a' do
    let(:lib) { files('a', 16) }

    it 'flags it' do
      expect(offenses).to eq(['lib/a has 16 files, 15 is the most'])
    end

    it 'holds the place of the file' do
      expect(spots("x = 1\ny = 2")).to eq([[1, 0, 5]])
    end
  end

  context 'with 16 md files in lib/mars' do
    let(:lib) { files('mars', 16, '.md') }

    it 'flags it' do
      expect(offenses).to eq(['lib/mars has 16 files, 15 is the most'])
    end
  end

  context 'with 16 files in lib/a and 17 in lib/b' do
    let(:lib) { files('a', 16) + files('b', 17) }
    let(:want) { [most('lib/a', 16), most('lib/b', 17)].join("\n") }

    it 'names each bad folder on its own line' do
      expect(offenses).to eq([want])
    end
  end

  context 'with 15 files and a subfolder of 3' do
    let(:lib) { files('a', 15) + files('a/b', 3) }

    it 'does not count the subfolder' do
      expect(offenses).to eq([])
    end
  end

  context 'with 16 files in the spec root' do
    let(:spec) { files(nil, 16) }

    it 'flags the root' do
      expect(offenses).to eq(['spec has 16 files, 15 is the most'])
    end
  end

  context 'with 16 files in a fixtures folder' do
    let(:features) { files('support/fixtures/a', 16) }

    it 'flags it, no skip' do
      expect(offenses).to eq([most('features/support/fixtures/a', 16)])
    end
  end

  context 'with 3 files' do
    let(:lib) { files('a', 3) }

    it 'changes the checksum when a file is added' do
      expect { grow }.to change { checksum }
    end
  end

  context 'with no Roots and no Skip' do
    let(:cop_config) { { 'Max' => 15 } }
    let(:lib) { files('a', 16) }

    it 'accepts and raises no error' do
      expect(offenses).to eq([])
    end
  end
end
