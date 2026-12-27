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

  {
    accepts: [
      [
        'accepts a stub of Open3 with a block',
        "stub(Open3).capture3('git', 'status') { mars }"
      ],
      ['accepts a stub! of Open3', 'stub!(Open3).capture3(mars)'],
      ['accepts a mock of Open3', 'mock(Open3).capture3(mars)'],
      ['accepts a mock! of Open3', 'mock!(Open3).capture3(mars)'],
      ['accepts dont_allow of Open3', 'dont_allow(Open3)'],
      ['accepts File.join', 'File.join(mars, sol)'],
      ['accepts File.basename', 'File.basename(mars)'],
      ['accepts File as an argument', 'allow(File).to receive(:read)'],
      ['accepts system on another object', 'dude.system(mars)'],
      ['accepts a helper named fork', 'fork(mars)']
    ],
    finds: [
      ['finds a temp folder', 'Dir.mktmpdir', 'Dir.mktmpdir'],
      ['finds a write to disk', 'File.write(mars)', 'File.write(mars)'],
      [
        'finds a write to disk behind two colons',
        '::File.write(mars)',
        '::File.write(mars)'
      ],
      ['finds a read from disk', 'File.read(mars)', 'File.read(mars)'],
      ['finds FileUtils', 'FileUtils.mkdir(mars)', 'FileUtils'],
      ['finds Tempfile', 'Tempfile.new(mars)', 'Tempfile'],
      ['finds Open3', 'Open3.capture2(mars)', 'Open3'],
      ['finds allow of Open3', 'allow(Open3)', 'Open3'],
      ['finds stub.proxy of Open3', 'stub.proxy(Open3)', 'Open3'],
      [
        'finds a read inside the block of a stub',
        'stub(mars).y { File.read(sol) }',
        'File.read(sol)'
      ],
      [
        'finds Open3 inside the block of a stub',
        'stub(mars).y { Open3.capture2(sol) }',
        'Open3'
      ],
      [
        'finds a real call inside the block of a stub of the same class',
        'stub(Open3) { Open3.capture3(mars) }',
        'Open3'
      ],
      ['finds Pathname', 'Pathname.new(mars)', 'Pathname'],
      ['finds PTY with colons in front', '::PTY.spawn(mars)', '::PTY'],
      ['finds a require of tmpdir', "require 'tmpdir'", "require 'tmpdir'"],
      [
        'finds a require of pty and pathname',
        "require 'pty'\nrequire 'pathname'",
        "require 'pty'",
        "require 'pathname'"
      ],
      ['finds system with no receiver', 'system(mars)', 'system(mars)'],
      ['finds Kernel.system', 'Kernel.system(mars)', 'Kernel.system(mars)'],
      ['finds Process.spawn', 'Process.spawn(mars)', 'Process.spawn(mars)'],
      ['finds backticks', '`ls`', '`ls`'],
      ['finds %x', '%x(ls)', '%x(ls)'],
      [
        'finds load_file in a spec',
        'YAML.load_file(mars)',
        'YAML.load_file(mars)'
      ]
    ]
  }.each_value do |rows|
    rows.each do |name, source, *things|
      it(name) { expect(found(source)).to eq(things.map(&method(:msg))) }
    end
  end
end
