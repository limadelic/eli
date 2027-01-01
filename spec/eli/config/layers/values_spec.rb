require_relative '../../../spec_helper'

module Eli
  module Config
    module Layers
      RSpec.describe Values do
        subject(:config) { described_class.new(dir, home) }

        let(:dir) { '/proj/sub' }
        let(:home) { '/home' }
        let(:near) { '/proj/sub/.eli.yml' }
        let(:far) { '/proj/.eli.yml' }
        let(:skills) { '/home/.claude/skills/.eli.yml' }
        let(:present) { [] }
        let(:layers) { {} }
        let(:note) { "#{near} does not parse" }
        let(:raised) { raise_error(Output::Error, note) }

        before do
          stub(Disk).expand { |path| path }
          stub(Disk).ascend(dir) { ['/proj/sub', '/proj'] }
          stub(Disk).join { |*parts| parts.join('/') }
          stub(Utf8).of { |text| text }
          stub(Layer).present? { |path| present.include?(path.to_s) }
          stub(Layer).new { |path| layer(path.to_s) }
          stub(Layer).label do |path, cwd, base|
            path.to_s if cwd == dir && base
          end
        end

        def layer(path)
          data = { notes: [], map: {}, rel: path }.merge(layers.fetch(path, {}))
          item = Object.new
          stub(item).ok? { data[:notes].empty? }
          data.each { |name, value| stub(item).__send__(name) { value } }
          item
        end

        it('labels the file in its folder') { expect(config.label).to eq(near) }

        context 'with the default cwd' do
          let(:config) { described_class.new(dir, home) }

          it('labels the file') { expect(config.label).to eq(near) }
        end

        context 'with branches in the folder and in a parent' do
          let(:present) { [near, far] }
          let(:layers) do
            {
              near => { map: { 'branches' => ['mars'] } },
              far => { map: { 'branches' => ['sol'] } }
            }
          end

          it('takes the nearest') { expect(config.branches).to eq(['mars']) }
        end

        context 'with branches in a parent' do
          let(:present) { [far] }
          let(:layers) { { far => { map: { 'branches' => ['sol'] } } } }

          it('takes the parent') { expect(config.branches).to eq(['sol']) }
        end

        context 'with a nearer file that has no branches' do
          let(:present) { [near, far] }
          let(:layers) do
            {
              near => { map: { 'moon' => 1 } },
              far => { map: { 'branches' => ['sol'] } }
            }
          end

          it('skips it') { expect(config.branches).to eq(['sol']) }
        end

        context 'with branches in the home file only' do
          let(:present) { [skills] }
          let(:layers) { { skills => { map: { 'branches' => ['moon'] } } } }

          it('takes the home file') { expect(config.branches).to eq(['moon']) }
        end

        context 'with no file' do
          it('is empty') { expect(config.branches).to eq([]) }
        end

        context 'with an empty file' do
          let(:present) { [near] }

          it('is empty') { expect(config.branches).to eq([]) }
        end

        context 'with a folder named like the file' do
          let(:present) { [skills] }
          let(:layers) do
            {
              near => { map: { 'branches' => ['sol'] } },
              skills => { map: { 'branches' => ['moon'] } }
            }
          end

          it('skips it') { expect(config.branches).to eq(['moon']) }
        end

        context 'with branches that is not a list' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => 5 } } } }
          let(:note) { "#{near} branches: invalid value 5" }

          it('raises it') { expect { config.branches }.to raised }
        end

        context 'with branches that is a string' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => 'moon' } } } }
          let(:note) { "#{near} branches: invalid value \"moon\"" }

          it('raises it') { expect { config.branches }.to raised }
        end

        context 'with a list that has a value that is not a string' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => [5] } } } }
          let(:note) { "#{near} branches: invalid value [5]" }

          it('raises it') { expect { config.branches }.to raised }
        end

        context 'with a yaml date' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => '2026-12-24' } } } }
          let(:note) { "#{near} branches: invalid value \"2026-12-24\"" }

          it('raises it') { expect { config.branches }.to raised }
        end

        context 'with a file that does not parse' do
          let(:present) { [near] }
          let(:layers) { { near => { notes: [note] } } }

          it('raises its note') { expect { config.branches }.to raised }
        end

        context 'with two notes' do
          let(:present) { [near] }
          let(:layers) { { near => { notes: %w[one two] } } }
          let(:note) { "one\ntwo" }

          it('raises both') { expect { config.branches }.to raised }
        end

        context 'with other keys in the file' do
          let(:present) { [near] }
          let(:fields) do
            { 'branches' => ['mars'], 'global' => { 'lines' => 1 } }
          end
          let(:layers) { { near => { map: fields } } }
          let(:want) { { 'lines' => 1 } }

          it('reads it') { expect(config.section('global')).to eq(want) }
        end

        context 'with a section in the folder' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'global' => { 'lines' => 1 } } } } }

          it 'reads the file' do
            expect(config.section('global')).to eq('lines' => 1)
          end
        end

        context 'with a section only in a parent' do
          let(:present) { [far] }
          let(:layers) { { far => { map: { 'global' => { 'lines' => 1 } } } } }

          it('is empty') { expect(config.section('global')).to eq({}) }
        end

        context 'with an unknown key in the file' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'globl' => 1 } } } }

          it('names it') do
            expect(config.unknown).to eq(["#{near} unknown key globl"])
          end
        end

        context 'with no unknown key in the file' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => ['mars'] } } } }

          it('is empty') { expect(config.unknown).to eq([]) }
        end

        context 'with no file for unknown keys' do
          it('is empty') { expect(config.unknown).to eq([]) }
        end

        context 'with no file in the folder' do
          let(:layers) { { near => { map: { 'global' => { 'lines' => 1 } } } } }

          it('is empty') { expect(config.section('global')).to eq({}) }
        end

        context 'with no section in the file' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'branches' => ['mars'] } } } }

          it('is empty') { expect(config.section('global')).to eq({}) }
        end

        context 'with a file that does not parse for a section' do
          let(:present) { [near] }
          let(:layers) { { near => { notes: [note] } } }

          it 'raises its note' do
            expect { config.section('global') }.to raised
          end
        end

        context 'with an empty global' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'global' => nil } } } }

          it('is empty') { expect(config.section('global')).to eq({}) }
        end

        context 'with a global that is not a map' do
          let(:present) { [near] }
          let(:layers) { { near => { map: { 'global' => 5 } } } }

          it('keeps it as is') { expect(config.section('global')).to eq(5) }
        end

        context 'with regions named by numbers and yes' do
          let(:present) { [near] }
          let(:regions) { { 1 => nil, true => nil } }
          let(:fields) { { 'global' => { 'regions' => regions } } }
          let(:layers) { { near => { map: fields } } }
          let(:want) { { 'regions' => { '1' => nil, 'true' => nil } } }

          it('reads names as text') do
            expect(config.section('global')).to eq(want)
          end
        end

        context 'with empty regions' do
          let(:present) { [near] }
          let(:fields) { { 'global' => { 'regions' => nil } } }
          let(:layers) { { near => { map: fields } } }

          it('has no regions') { expect(config.section('global')).to eq({}) }
        end

        context 'with regions that is not a map' do
          let(:present) { [near] }
          let(:fields) { { 'global' => { 'regions' => 5 } } }
          let(:layers) { { near => { map: fields } } }
          let(:want) { { 'regions' => 5 } }

          it('keeps it as is') { expect(config.section('global')).to eq(want) }
        end

        context 'with the home file' do
          let(:present) { [skills] }
          let(:layers) { { skills => { map: { 'branches' => ['moon'] } } } }
          it('takes the home file') { expect(config.branches).to eq(['moon']) }
        end
      end
    end
  end
end
