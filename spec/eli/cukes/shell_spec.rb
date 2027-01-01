module Eli
  RSpec.describe Cukes::Shell do
    subject(:found) do
      described_class.new(scenarios).findings.map { |f| [f.line, f.text] }
    end

    let(:reason) { 'is not a command, > runs a command' }

    def node(line, text)
      Object.new.tap do |object|
        stub(object).line { line }
        stub(object).text { text }
      end
    end

    def step(line, text)
      node(line, text).tap do |object|
        stub(object).command? { text.start_with?('> ') }
      end
    end

    def scene(steps, tables = [])
      Object.new.tap do |object|
        stub(object).steps { steps }
        stub(object).tables { tables }
      end
    end

    def shell(line, parses)
      status = Object.new
      stub(status).success? { parses }
      stub(Output::Command).run(['bash', '-n', '-c', line]) { ['', '', status] }
    end

    {
      'Agent(x, model haiku)' => [false, 'Agent(...)'],
      '<call>' => [false, '<call>'],
      'Read(a.md)' => [false, 'Read(...)'],
      'dude otter off' => [true, nil],
      'HOME=/x eli y' => [true, nil],
      'a | b && c' => [true, nil],
      'cp a b' => [true, nil],
      'frob x' => [true, nil]
    }.each do |line, (parses, name)|
      context "with a plain step #{line}" do
        let(:scenarios) { [scene([step(3, "> #{line}")])] }

        before { shell(line, parses) }

        it { expect(found).to eq(parses ? [] : [[3, "#{name} #{reason}"]]) }
      end
    end

    context 'with a step that is no command' do
      let(:scenarios) { [scene([step(3, 'dude otter off')])] }

      before { dont_allow(Output::Command).run }

      it { expect(found).to eq([]) }
    end

    context 'with a call in an outline' do
      let(:table) { [node(5, ['call']), node(6, ['Agent(x)'])] }
      let(:scenarios) { [scene([step(3, '> <call>')], [table])] }

      before { shell('Agent(x)', false) }

      it { expect(found).to eq([[6, "Agent(...) #{reason}"]]) }
    end

    context 'with two rows, one that parses' do
      let(:table) do
        [node(5, ['line']), node(6, ['otter off']), node(7, ['Agent(x)'])]
      end
      let(:scenarios) { [scene([step(3, '> dude <line>')], [table])] }

      before do
        shell('dude otter off', true)
        shell('dude Agent(x)', false)
      end

      it { expect(found).to eq([[7, "dude #{reason}"]]) }
    end

    context 'with a name that is not a header' do
      let(:table) { [node(5, ['call']), node(6, ['x'])] }
      let(:scenarios) { [scene([step(3, '> <word>')], [table])] }

      before { shell('<word>', false) }

      it { expect(found).to eq([[6, "<word> #{reason}"]]) }
    end

    context 'with a second examples block' do
      let(:first) { [node(5, ['call']), node(6, ['dude otter off'])] }
      let(:second) { [node(8, ['call']), node(9, ['Agent(x)'])] }
      let(:scenarios) { [scene([step(3, '> <call>')], [first, second])] }

      before do
        shell('dude otter off', true)
        shell('Agent(x)', false)
      end

      it { expect(found).to eq([[9, "Agent(...) #{reason}"]]) }
    end

    context 'with a NUL byte in the line' do
      let(:scenarios) { [scene([step(3, "> echo a\0b")])] }

      before { dont_allow(Output::Command).run }

      it { expect(found).to eq([[3, "echo #{reason}"]]) }
    end

    context 'with no bash' do
      let(:scenarios) { [scene([step(3, '> dude otter off')])] }
      let(:words) { ['bash', '-n', '-c', 'dude otter off'] }
      let(:missing) { ['', '', Output::Command::Missing.new('bash')] }
      let(:error) { Cukes::Shell::NoBash }

      before { stub(Output::Command).run(words) { missing } }

      it { expect { found }.to raise_error(error, 'bash is not installed') }
    end
  end
end
