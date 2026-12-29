module Eli
  module Schema
    RSpec.describe TemplateFile do
      let(:text) { '' }

      before { stub(described_class::Utf8).read { text } }

      describe '.data' do
        subject(:data) { described_class.data('moon') }

        context 'with a map' do
          let(:text) { "file: ~/moon.md\n" }

          it('gives the map') { expect(data).to eq('file' => '~/moon.md') }
        end

        {
          "- a\n" => 'moon.yml: wants a map',
          "" => 'moon.yml: wants a map'
        }.each do |yaml, message|
          context "with #{yaml.inspect}" do
            let(:text) { yaml }

            it('raises') { expect { data }.to raise_error(Error, message) }
          end
        end
      end
    end
  end
end
