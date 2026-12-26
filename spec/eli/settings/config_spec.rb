require 'fileutils'
require 'timeout'
require 'tmpdir'

RSpec.describe Eli::Settings::Config do
  around do |example|
    Dir.mktmpdir do |root|
      @root = root
      example.run
    end
  end

  def write(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def tree(*parts)
    File.join(@root, *parts)
  end

  def home
    tree('home')
  end

  it 'reads the branches of the nearest file' do
    write(tree('.eli.yml'), "branches: [sol]\n")
    write(tree('proj', '.eli.yml'), "branches: [mars]\n")

    expect(described_class.new(tree('proj'), home).branches).to eq(['mars'])
  end

  it 'reads the branches of a parent file' do
    write(tree('.eli.yml'), "branches: [sol]\n")
    FileUtils.mkdir_p(tree('proj'))

    expect(described_class.new(tree('proj'), home).branches).to eq(['sol'])
  end

  it 'skips a nearer file without the branches key' do
    write(tree('.eli.yml'), "branches: [sol]\n")
    write(tree('proj', '.eli.yml'), "moon: 1\n")

    expect(described_class.new(tree('proj'), home).branches).to eq(['sol'])
  end

  it 'reads the home file when no file in the tree has the key' do
    write(tree('home', '.claude', 'skills', '.eli.yml'), "branches: [moon]\n")
    FileUtils.mkdir_p(tree('proj'))

    expect(described_class.new(tree('proj'), home).branches).to eq(['moon'])
  end

  it 'is empty when no file has the key' do
    FileUtils.mkdir_p(tree('proj'))

    expect(described_class.new(tree('proj'), home).branches).to eq([])
  end

  it 'raises for a branches that is not a list' do
    write(tree('.eli.yml'), "branches: 5\n")

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml branches: invalid value 5')
  end

  it 'raises for a list that has a value that is not a string' do
    write(tree('.eli.yml'), "branches: [5]\n")
    FileUtils.mkdir_p(tree('proj'))

    expect { described_class.new(tree('proj'), home).branches }
      .to raise_error(
        Eli::Error, "#{tree('.eli.yml')} branches: invalid value [5]"
      )
  end

  it 'raises for a file that is not valid yaml' do
    write(tree('.eli.yml'), "a: [unclosed\n")

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'raises for a yaml date' do
    write(tree('.eli.yml'), "branches: 2026-12-24\n")

    expect { described_class.new(tree, home).branches }
      .to raise_error(
        Eli::Error, '.eli.yml branches: invalid value "2026-12-24"'
      )
  end

  it 'raises for a file that is a list' do
    write(tree('.eli.yml'), "- sol\n")

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml is not a map')
  end

  it 'raises for a file that is plain text' do
    write(tree('.eli.yml'), "sol\n")

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml is not a map')
  end

  it 'is empty for an empty file' do
    write(tree('.eli.yml'), '')

    expect(described_class.new(tree, home).branches).to eq([])
  end

  it 'raises for a file that cannot be read' do
    write(tree('.eli.yml'), "branches: [sol]\n")
    File.chmod(0, tree('.eli.yml'))

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml cannot be read')
  end

  it 'raises for a link to nothing' do
    File.symlink(tree('nowhere'), tree('.eli.yml'))

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml cannot be read')
    expect { described_class.new(tree, home).section('global') }
      .to raise_error(Eli::Error, '.eli.yml cannot be read')
  end

  it 'raises for a link to itself' do
    File.symlink(tree('.eli.yml'), tree('.eli.yml'))

    expect { described_class.new(tree, home).branches }
      .to raise_error(Eli::Error, '.eli.yml cannot be read')
    expect { described_class.new(tree, home).section('global') }
      .to raise_error(Eli::Error, '.eli.yml cannot be read')
  end

  it 'skips a named pipe named like the file' do
    File.mkfifo(tree('.eli.yml'))

    Timeout.timeout(2) do
      expect(described_class.new(tree, home).section('global')).to eq({})
      expect(described_class.new(tree, home).branches).to eq([])
    end
  end

  it 'skips a folder named like the file' do
    FileUtils.mkdir_p(tree('.eli.yml'))
    write(tree('home', '.claude', 'skills', '.eli.yml'), "branches: [moon]\n")

    expect(described_class.new(tree, home).branches).to eq(['moon'])
  end

  it 'reads the section of the file in its own folder only' do
    write(tree('.eli.yml'), "global:\n  lines: 1\n")
    FileUtils.mkdir_p(tree('proj'))

    expect(described_class.new(tree('proj'), home).section('global')).to eq({})
    expect(described_class.new(tree, home).section('global'))
      .to eq('lines' => 1)
  end

  context 'with other keys in the file' do
    before do
      write(tree('.eli.yml'), "branches: [mars]\nglobal:\n  lines: 1\n")
    end

    it 'reads only the global section of a file with other keys' do
      expect(described_class.new(tree, home).section('global'))
        .to eq('lines' => 1)
    end
  end

  it 'is empty for a section when there is no file' do
    expect(described_class.new(tree, home).section('global')).to eq({})
  end

  it 'raises for a section of a file that is not valid yaml' do
    write(tree('.eli.yml'), "global: [unclosed\n")

    expect { described_class.new(tree, home).section('global') }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'reads the names of regions as text' do
    write(tree('.eli.yml'), "global:\n  regions:\n    1:\n    true:\n")

    expect(described_class.new(tree, home).section('global'))
      .to eq('regions' => { '1' => nil, 'true' => nil })
  end

  it 'is empty for an empty global' do
    write(tree('.eli.yml'), "global:\n")

    expect(described_class.new(tree, home).section('global')).to eq({})
  end

  it 'has no regions key for empty regions' do
    write(tree('.eli.yml'), "global:\n  regions:\n")

    expect(described_class.new(tree, home).section('global')).to eq({})
  end

  it 'keeps regions that is not a map for the template to refuse' do
    write(tree('.eli.yml'), "global:\n  regions: 5\n")

    expect(described_class.new(tree, home).section('global'))
      .to eq('regions' => 5)
  end
end
