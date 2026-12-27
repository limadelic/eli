require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Stack do
  subject(:stack) { described_class.new('/proj/sub', '/home') }

  let(:files) { {} }
  let(:reals) { {} }
  let(:near) { '/proj/sub/.eli.yml' }
  let(:far) { '/proj/.eli.yml' }
  let(:skills) { '/home/.claude/skills/.eli.yml' }
  let(:fault) { 'patterns: duo is not a map' }

  before do
    stub(Eli::Settings::Layer).present? { |path| files.key?(path.to_s) }
    stub(Eli::Settings::Layer).new { |path| layer(path.to_s) }
    stub(Eli::Disk).real { |path| reals.fetch(path.to_s, path.to_s) }
  end

  def layer(path)
    item = Object.new
    attrs = { ok?: true, notes: [], map: {}, patterns: {}, bad_patterns: [] }
    attrs.merge(rel: path).merge(files[path])
      .each { |name, value| stub(item).__send__(name) { value } }
    item
  end

  it('has no notes without a config') do
    expect([stack.notes, stack.halted?]).to eq([[], false])
  end

  context 'with an unknown rule in a parent folder' do
    let(:files) { { far => { map: { 'foo' => 1 } } } }
    let(:want) { ["#{far} unknown rule foo"] }

    it('names it by its path') { expect(stack.notes).to eq(want) }
  end

  context 'with an invalid value' do
    let(:files) { { near => { map: { 'bullet' => 'x' } } } }
    let(:note) { "#{near} bullet: invalid value \"x\"" }
    let(:got) { [stack.halted?, stack.notes] }

    it('halts and gives its json') { expect(got).to eq([true, [note]]) }
  end

  context 'with an invalid value to check' do
    let(:files) { { near => { map: { 'bullet' => 'x' } } } }
    let(:note) { "#{near} bullet: invalid value \"x\"" }

    it('raises the note on check') do
      expect { stack.check }.to raise_error(Eli::Error, note)
    end
  end

  context 'with a file that does not parse' do
    let(:note) { "#{near} does not parse" }
    let(:files) { { near => { ok?: false, notes: [note] } } }

    it('raises the note on check') do
      expect { stack.check }.to raise_error(Eli::Error, note)
    end
  end

  context 'with an unknown rule to check' do
    let(:files) { { near => { map: { 'moon' => 1 } } } }
    let(:warned) { "#{near} unknown rule moon\n" }

    it('warns the note of an unknown rule') do
      expect { stack.check }.to output(warned).to_stderr
    end

    it('returns 2 for an unknown rule') { expect(stack.check).to eq(2) }
  end

  context 'with a cwd layer and a home layer with one key' do
    let(:files) do
      {
        near => { map: { 'steps' => 1, 'moon' => 1 } },
        skills => { map: { 'steps' => 5, 'mars' => 1 } }
      }
    end
    let(:got) { [stack.notes, stack.merged['steps']] }
    let(:notes) { ["#{near} unknown rule moon", "#{skills} unknown rule mars"] }
    let(:want) { [notes, 1] }

    it('reads home last and the cwd value wins') do
      expect(got).to eq(want)
    end
  end

  context 'with a parent and a cwd layer' do
    let(:files) do
      {
        far => { map: { 'steps' => 5, 'sections' => 3 } },
        near => { map: { 'steps' => 1 } }
      }
    end

    it('merges with the nearest value winning') do
      expect(stack.merged).to eq('steps' => 1, 'sections' => 3)
    end
  end

  context 'with a cwd layer that does not parse' do
    let(:note) { "#{near} does not parse" }
    let(:files) do
      {
        far => { map: { 'steps' => 5 } },
        near => { ok?: false, notes: [note], map: { 'moon' => 1 } }
      }
    end

    it('leaves that layer out of the merge') do
      expect(stack.merged).to eq('steps' => 5)
    end

    it('gives no note from that layer') { expect(stack.notes).to eq([note]) }
  end

  context 'with two paths to one file' do
    let(:reals) { { skills => far } }
    let(:files) do
      { far => { map: { 'moon' => 1 } }, skills => { map: { 'moon' => 1 } } }
    end

    it('reads the file once and keeps the first path') do
      expect(stack.notes).to eq(["#{far} unknown rule moon"])
    end
  end

  context 'with a home layer and a cwd layer' do
    let(:files) do
      { skills => { map: { 'steps' => 5 } }, near => { map: { 'steps' => 1 } } }
    end

    it('lets the folder config win over home') do
      expect(stack.merged).to eq('steps' => 1)
    end
  end

  context 'with a pattern name in two layers' do
    let(:files) do
      {
        skills => { patterns: { 'duo' => { 'claude' => 'CLAUDE.md' } } },
        near => { patterns: { 'duo' => { 'claude' => 'NOTES.md' } } }
      }
    end

    it('takes the name whole from the nearest layer') do
      expect(stack.patterns).to eq('duo' => { 'claude' => 'NOTES.md' })
    end
  end

  context 'with a different pattern name in each layer' do
    let(:files) do
      {
        skills => { patterns: { 'duo' => { 'claude' => 'CLAUDE.md' } } },
        near => { patterns: { 'trio' => { 'claude' => 'NOTES.md' } } }
      }
    end

    it('keeps the pattern names of every layer') do
      expect(stack.patterns.keys).to contain_exactly('duo', 'trio')
    end
  end

  context 'with a pattern fault' do
    let(:files) { { near => { bad_patterns: [fault] } } }
    let(:got) { [stack.notes, stack.halted?] }

    it('names the fault with its path and halts') do
      expect(got).to eq([["#{near} #{fault}"], true])
    end
  end

  context 'with value faults and unknown rules' do
    let(:rules) do
      { 'moon' => 1, 'sections' => 'moon', 'bullet' => 'mars', 'mars' => 1 }
    end
    let(:files) { { near => { map: rules } } }
    let(:want) do
      [
        "#{near} sections: invalid value \"moon\"",
        "#{near} bullet: invalid value \"mars\"",
        "#{near} unknown rule moon",
        "#{near} unknown rule mars"
      ]
    end

    it('lists value faults, then unknown rules, in file order') do
      expect(stack.notes).to eq(want)
    end
  end

  context 'with unknown rules' do
    let(:files) { { near => { map: { 'moon' => 1, 'mars' => 1 } } } }
    let(:want) { ["#{near} unknown rule moon", "#{near} unknown rule mars"] }

    it('lists them in file order') { expect(stack.notes).to eq(want) }
  end

  context 'with unknown rules and a pattern fault' do
    let(:files) { { near => { map: { 'moon' => 1 }, bad_patterns: [fault] } } }
    let(:want) { ["#{near} unknown rule moon", "#{near} #{fault}"] }

    it('lists the pattern fault after the unknown rules') do
      expect(stack.notes).to eq(want)
    end
  end
end
