RSpec.describe Eli::Pr::Diff do
  it 'counts a file for each numstat row' do
    expect(described_class.new("3\t0\ta.md\n1\t2\tb.md\n").files).to eq(2)
  end

  it 'adds the added lines of each row' do
    expect(described_class.new("3\t0\ta.md\n1\t2\tb.md\n").added).to eq(4)
  end

  it 'counts a binary row as a file with 0 lines' do
    diff = described_class.new("-\t-\tlogo.png\n5\t1\tb.md\n")

    expect(diff.files).to eq(2)
    expect(diff.added).to eq(5)
  end

  it 'has no files and no lines with no numstat' do
    diff = described_class.new('')

    expect(diff.files).to eq(0)
    expect(diff.added).to eq(0)
  end
end
