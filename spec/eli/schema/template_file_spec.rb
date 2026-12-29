module Eli
  module Schema
    RSpec.describe TemplateFile do
      let(:error) { Output::Error }
      let(:text) { '' }

      before { stub(described_class::Utf8).read { text } }

      describe '.data' do
        subject(:data) { described_class.data('moon.yml') }

        context 'with a map' do
          let(:text) { "file: ~/moon.md\n" }

          it('gives the map') { expect(data).to eq('file' => '~/moon.md') }
        end

        context 'through the yaml port' do
          let(:text) { "file: ~/moon.md\n" }

          before do
            mock(described_class::Yaml).load(text) { { 'file' => 'x' } }
          end

          it('gives the port data') { expect(data).to eq('file' => 'x') }
        end

        {
          "a: [\n" => 'does not parse',
          "file: a\nfile: b\n" => 'key written two times'
        }.each do |yaml, why|
          context "with a broken template that #{why}" do
            let(:text) { yaml }

            it('breaks') { expect { data }.to raise_error(Config::Broken) }
          end
        end

        {
          "- a\n" => 'moon.yml: wants a map',
          "" => 'moon.yml: wants a map'
        }.each do |yaml, message|
          context "with #{yaml.inspect}" do
            let(:text) { yaml }

            it('raises') { expect { data }.to raise_error(error, message) }
          end
        end
      end
    end
  end
end
