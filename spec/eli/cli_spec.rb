RSpec.describe Eli::CLI do
  it 'prints the core rules and returns 0' do
    cli = described_class.new(%w[rules core])

    expect { expect(cli.run).to eq(0) }
      .to output(Eli::Rules.lines('core').join("\n") + "\n").to_stdout
  end

  it 'prints the pr lines and returns 1' do
    allow(Eli::Pr).to receive(:check).and_return(['pr/x is bad'])
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(1) }
      .to output("pr/x is bad\n").to_stdout
  end

  it 'prints nothing and returns 0 when pr is clean' do
    allow(Eli::Pr).to receive(:check).and_return([])
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(0) }.to output('').to_stdout
  end

  it 'prints a config error to stderr and returns 2' do
    allow(Eli::Pr).to receive(:check)
      .and_raise(Eli::Error, '.eli.yml branches: invalid value 5')
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(2) }
      .to output('').to_stdout
      .and output(".eli.yml branches: invalid value 5\n").to_stderr
  end
end
