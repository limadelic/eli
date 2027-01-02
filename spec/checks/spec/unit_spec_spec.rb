require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/spec/unit_spec'

module RuboCop
  module Cop
    module Eli
      describe UnitSpec do
        include Spots

        let(:config) { Config.new('Eli/UnitSpec' => {}) }
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source).map(&:message)
        end

        def msg(offense)
          format('A spec is a unit test; %s needs a cuke.', offense)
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
            ['accepts a helper named fork', 'fork(mars)'],
            ['accepts File.dirname', 'File.dirname(mars)'],
            ['accepts File.extname', 'File.extname(mars)'],
            ['accepts File.split', 'File.split(mars)'],
            ['accepts File.fnmatch', 'File.fnmatch(mars, sol)'],
            ['accepts File.fnmatch?', 'File.fnmatch?(mars, sol)'],
            ['accepts File.expand_path', 'File.expand_path(mars)'],
            ['accepts a tmpdir string that is not a require', "puts 'tmpdir'"],
            [
              'accepts a require of a name that is not a string',
              'require(mars)'
            ],
            ['accepts a bare require', 'require'],
            ['accepts a require of a lib not in LIBS', "require 'json'"]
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
            [
              'finds a require of tmpdir',
              "require 'tmpdir'",
              "require 'tmpdir'"
            ],
            [
              'finds a require of pty and pathname',
              "require 'pty'\nrequire 'pathname'",
              "require 'pty'",
              "require 'pathname'"
            ],
            ['finds system with no receiver', 'system(mars)', 'system(mars)'],
            [
              'finds Kernel.system',
              'Kernel.system(mars)',
              'Kernel.system(mars)'
            ],
            [
              'finds Process.spawn',
              'Process.spawn(mars)',
              'Process.spawn(mars)'
            ],
            ['finds backticks', '`ls`', '`ls`'],
            ['finds %x', '%x(ls)', '%x(ls)'],
            [
              'finds load_file in a spec',
              'YAML.load_file(mars)',
              'YAML.load_file(mars)'
            ],
            ['finds a bare Open3', 'Open3', 'Open3'],
            [
              'finds a stub of Open3 on another object',
              'dude.stub(Open3).capture3(mars)',
              'Open3'
            ],
            [
              'finds Open3 after the first argument of a stub',
              'stub(mars, Open3)',
              'Open3'
            ],
            ['finds IO.read', 'IO.read(mars)', 'IO.read(mars)'],
            [
              'finds a require of tempfile',
              "require 'tempfile'",
              "require 'tempfile'"
            ],
            [
              'finds a require of fileutils',
              "require 'fileutils'",
              "require 'fileutils'"
            ],
            ['finds a require of open3', "require 'open3'", "require 'open3'"],
            ['finds exec with no receiver', 'exec(mars)', 'exec(mars)'],
            [
              'finds safe_load_file in a spec',
              'YAML.safe_load_file(mars)',
              'YAML.safe_load_file(mars)'
            ],
            [
              'finds unsafe_load_file in a spec',
              'YAML.unsafe_load_file(mars)',
              'YAML.unsafe_load_file(mars)'
            ]
          ]
        }.each_value do |rows|
          rows.each do |name, source, *things|
            it(name) { expect(found(source)).to eq(things.map(&method(:msg))) }
          end
        end

        {
          'holds the place of a disk call' =>
            ["x = 1\nFile.write(mars)", [[2, 0, 16]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source)).to eq(spot) }
        end
      end
    end
  end
end
