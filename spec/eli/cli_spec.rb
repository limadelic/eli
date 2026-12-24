RSpec.describe Eli::CLI do
  it 'prints the core rules and returns 0' do
    cli = described_class.new(%w[rules core])

    expect { expect(cli.run).to eq(0) }
      .to output(Eli::Rules.lines('core').join("\n") + "\n").to_stdout
  end
end
