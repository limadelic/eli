require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Run do
  include Capture

  subject(:run) { described_class.new(['CLAUDE.md'], '/proj', '/home') }

  let(:stack) { Object.new }
  let(:template) { Object.new }
  let(:checker) { Object.new }
  let(:found) { [] }
  let(:notes) { [] }
  let(:note) { '.eli.yml unknown rule foo' }
  let(:halted) { false }
  let(:unknown) { false }
  let(:present) { true }
  let(:readable) { true }
  let(:wide) { false }
  let(:fault) { Eli::Fault.new(1, nil, 'bullet * must be -') }
  let(:bullet) { Eli::Claude::Hit.new('CLAUDE.md', fault) }
  let(:result) do
    streams = Array.new(2) { StringIO.new }
    code = swap(streams) { run.code }
    [code, *streams.map(&:string)]
  end

  before do
    stub(Eli::Settings::Stack).new('/proj', '/home') { stack }
    stub(Eli::Claude::Skills).new(stack, '/home') { Object.new }
    stub(Eli::Template).new('claude', anything) { template }
    stub(Eli::Kind).of('CLAUDE.md') { :claude }
    stub(Eli::Local::Walk).present?('CLAUDE.md') { present }
    stub(Eli::Local::Walk).open?('CLAUDE.md') { readable }
    stub(Eli::Local::Order).memo { Hash.new { |_, text| text } }
    stub(Eli::Claude::Lint).new('CLAUDE.md', template) { checker }
    stub(checker).hits { wide ? raise(Eli::Wide) : found }
    stub(stack).notes { notes }
    stub(stack).halted? { halted }
    stub(stack).unknown? { unknown }
  end

  def row(text) = "#{text}\n"

  it('gives 0 for a clean CLAUDE.md') { expect(result).to eq([0, '', '']) }

  context 'with a bullet' do
    let(:found) { [bullet] }

    it('gives 1 and the bullet') { expect(result).to eq([1, row(bullet), '']) }
  end

  context 'with a bullet and an unknown key' do
    let(:found) { [bullet] }
    let(:unknown) { true }
    let(:notes) { [note] }
    let(:want) { [2, row(bullet), row(note)] }

    it('exits 2 and shows the bullet') { expect(result).to eq(want) }

    it('names the key on stderr') { expect(result.last).to eq(row(note)) }
  end

  context 'with an invalid value' do
    let(:found) { [bullet] }
    let(:halted) { true }
    let(:notes) { ['.eli.yml bullet: invalid value "x"'] }
    let(:want) { [2, '', row(notes[0])] }

    it('halts and does not lint') { expect(result).to eq(want) }
  end

  context 'with bullet and sections in the config' do
    before { dont_allow(stack).merged }

    it('does not apply it to a CLAUDE.md') { expect(result).to eq([0, '', '']) }
  end

  context 'with patterns in the config' do
    let(:found) { [bullet] }
    before { dont_allow(stack).patterns }

    it('keeps the template mark') { expect(result).to eq([1, row(bullet), '']) }
  end

  context 'with a missing CLAUDE.md' do
    let(:present) { false }
    let(:want) { [2, '', row('no file CLAUDE.md')] }

    it('names the file and lints none') { expect(result).to eq(want) }
  end

  context 'with an unreadable CLAUDE.md' do
    let(:found) { [bullet] }
    let(:readable) { false }
    let(:want) { [2, '', row('CLAUDE.md cannot be read')] }

    it('gives 2 and names the file') { expect(result).to eq(want) }
  end

  context 'with a file that is not UTF-8' do
    let(:wide) { true }
    let(:want) { [2, '', row('CLAUDE.md is not UTF-8')] }

    it('gives 2 and names the file') { expect(result).to eq(want) }
  end
end
