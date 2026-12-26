require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Checks::Links do
  let(:dir) { Dir.mktmpdir }

  after { FileUtils.remove_entry(dir) }

  def faults(text)
    document = Eli::Md::Document.new(text, dir)
    described_class.new(document, 'exist').faults
      .map { |fault| [fault.line, fault.region, fault.text] }
  end

  def touch(path)
    FileUtils.mkdir_p(File.dirname(File.join(dir, path)))
    File.write(File.join(dir, path), '')
  end

  it 'gives a fault on the line of a link to a missing file' do
    expect(faults("# Pro\n- [a](moon.md)\n"))
      .to eq([[2, 'Pro', 'link moon.md is not there']])
  end

  it 'gives no region before the first heading' do
    expect(faults("- [a](moon.md)\n"))
      .to eq([[1, nil, 'link moon.md is not there']])
  end

  it 'gives no fault for a link to a file that is there' do
    touch('moon.md')
    expect(faults("[a](moon.md)\n")).to eq([])
  end

  it 'resolves a link from the folder of the file' do
    touch('sol/notes.md')
    expect(faults("[a](sol/notes.md) and [b](sol/)\n")).to eq([])
  end

  it 'resolves a link to the parent folder' do
    expect(faults("[a](../)\n")).to eq([])
  end

  it 'fails a folder link with a slash when the name is a file' do
    touch('notes.md')
    expect(faults("[a](notes.md/)\n"))
      .to eq([[1, nil, 'link notes.md/ is not there']])
  end

  it 'gives a fault for a link to a folder that is not there' do
    expect(faults("[a](sol/)\n"))
      .to eq([[1, nil, 'link sol/ is not there']])
  end

  it 'cuts an anchor before the look on disk' do
    touch('moon.md')
    expect(faults("[a](moon.md#part)\n")).to eq([])
  end

  it 'cuts a query before the look on disk' do
    expect(faults("[a](moon.md?x=1)\n"))
      .to eq([[1, nil, 'link moon.md is not there']])
  end

  it 'gives no fault for an anchor only' do
    expect(faults("[a](#part)\n")).to eq([])
  end

  it 'gives no fault for a web link or a mail link' do
    expect(faults("[a](https://example.com/x) [b](mailto:a@b.c)\n")).to eq([])
  end

  it 'gives no fault for an absolute or home path' do
    expect(faults("[a](/etc/nothing) [b](~/nothing.md)\n")).to eq([])
  end

  it 'gives a fault for each link on a line' do
    expect(faults("[a](x.md) and [b](y.md)\n"))
      .to eq(
        [
          [1, nil, 'link x.md is not there'],
          [1, nil, 'link y.md is not there']
        ]
      )
  end

  it 'decodes percent escapes before the look on disk' do
    touch('my notes.md')
    expect(faults("[a](my%20notes.md)\n")).to eq([])
  end

  it 'gives a fault for a link to a path with a null byte' do
    expect(faults("[a](a%00b.md)\n"))
      .to eq([[1, nil, 'link a%00b.md is not there']])
  end

  it 'gives no fault for an image' do
    expect(faults("![a](moon.md)\n")).to eq([])
  end

  it 'gives no fault in fenced code or front matter' do
    expect(faults("---\n[a](moon.md)\n---\n```\n[b](sol.md)\n```\n")).to eq([])
  end

  it 'gives a fault for a link in a footnote' do
    expect(faults("Note[^1].\n\n[^1]: [b](moon.md)\n"))
      .to eq([[3, nil, 'link moon.md is not there']])
  end

  it 'gives a fault for a reference definition' do
    expect(faults("[x]: moon.md\n"))
      .to eq([[1, nil, 'link moon.md is not there']])
  end

  it 'gives a fault for a target in angle brackets with a space' do
    expect(faults("[a](<my file.md>)\n"))
      .to eq([[1, nil, 'link my file.md is not there']])
  end

  it 'gives no fault for a badge image inside a web link' do
    expect(faults("[![alt](badge.png)](https://example.com)\n")).to eq([])
  end
end
