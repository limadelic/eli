require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'disk' }

        context 'disk finds with no Adapters' do
          {
            'File read' => ['File.read(x)', 'File.read'],
            'File open with colons' => ['::File.open(x)', '::File.open'],
            'File as value' => ['run(io: File)', 'File'],
            'File as when body' => ['case x; when 1 then File; end', 'File'],
            'Dir glob' => ['Dir.glob(x)', 'Dir.glob'],
            'Dir as value' => ['run(dirs: Dir)', 'Dir'],
            'FileUtils call' => ['FileUtils.mv(a, b)', 'FileUtils.mv'],
            'FileUtils as value' => ['run(tools: FileUtils)', 'FileUtils'],
            'Tempfile new' => ['Tempfile.new(x)', 'Tempfile.new'],
            'Find find' => ['Find.find(x)', 'Find.find'],
            'Find prune' => ['Find.prune', 'Find.prune'],
            'Find class superclass' => ['class Find < File; end', 'File'],
            'FileTest call' => ['FileTest.exist?(x)', 'FileTest.exist?'],
            'File::Stat new' => ['File::Stat.new(x)', 'File::Stat.new'],
            'File::Stat as value' => ['run(stat: File::Stat)', 'File::Stat'],
            'File::Stat new stays disk' =>
              ['File::Stat.new(x)', 'File::Stat.new'],
            'IO read' => ['IO.read(x)', 'IO.read'],
            'IO copy_stream' => ['IO.copy_stream(x, y)', 'IO.copy_stream'],
            'bare open' => ['open(x)', 'open'],
            'Kernel open' => ['Kernel.open(x)', 'Kernel.open'],
            'Pathname glob' => ['Pathname.glob(x)', 'Pathname.glob'],
            'Pathname safe read' =>
              ['Pathname.new(x)&.read', 'Pathname.new(x).read'],
            'Pathname chain read' =>
              ['Pathname(x).join(y).read', 'Pathname(x).join(y).read'],
            'Pathname new exist' =>
              ['Pathname.new(x).exist?', 'Pathname.new(x).exist?'],
            'Pathname chain stops at first call' =>
              ['Pathname(x).read.lines', 'Pathname(x).read'],
            'Pathname chain through sub' =>
              ['Pathname(x).sub(a, b).read', 'Pathname(x).sub(a, b).read'],
            'YAML load_file' => ['YAML.load_file(x)', 'YAML.load_file'],
            'Psych safe_load_file' =>
              ['Psych.safe_load_file(x)', 'Psych.safe_load_file'],
            'JSON load_file' => ['JSON.load_file(x)', 'JSON.load_file'],
            'CSV read' => ['CSV.read(x)', 'CSV.read']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'disk accepts plain object methods on a Pathname' do
          {
            'equal' => 'Pathname.new(x) == y',
            'not equal' => 'Pathname.new(x) != y',
            'hash' => 'Pathname.new(x).hash',
            'eql' => 'Pathname.new(x).eql?(y)',
            'inspect' => 'Pathname.new(x).inspect',
            'is_a' => 'Pathname.new(x).is_a?(Pathname)',
            'nil' => 'Pathname.new(x).nil?',
            'dup' => 'Pathname.new(x).dup',
            'then' => 'Pathname.new(x).then { |p| p }',
            'tap' => 'Pathname.new(x).tap { |p| p }',
            'freeze' => 'Pathname.new(x).freeze'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'disk accepts with no Adapters' do
          {
            'File join' => 'File.join(a, b)',
            'File expand_path' => "File.expand_path('pr.yml', __dir__)",
            'File absolute_path' => 'File.absolute_path(x)',
            'File fnmatch' => 'File.fnmatch?(x, y)',
            'File constant' => 'File::SEPARATOR',
            'File NULL to_s' => 'File::NULL.to_s',
            'File SEPARATOR freeze' => 'File::SEPARATOR.freeze',
            'Mars File' => 'Mars::File.read(x)',
            'is_a File' => 'x.is_a?(File)',
            'Find class' => 'class Find; end',
            'Find subclass' => 'class Find < Base; end',
            'Find module' => 'module Find; end',
            'Find new' => 'Find.new(1)',
            'when File' => 'case x; when File then 1; end',
            'rescue File' => 'begin; x; rescue File; end',
            'Pathname new' => 'Pathname.new(x)',
            'Pathname call' => 'Pathname(x)',
            'Pathname join' => 'Pathname(x).join(y)',
            'Pathname to_s' => 'Pathname.new(x).to_s',
            'Pathname ascend then map' => 'Pathname.new(x).ascend.map(&:to_s)',
            'bare named local' => 'def go(bare); bare.open(x); end',
            'injected object' => '@disk.read(x)',
            'string' => "'File.read(x)'",
            'symbol' => ':File'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
