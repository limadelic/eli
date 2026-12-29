require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Field do
          subject(:field) { described_class.new(doc, id, max) }

          let(:doc) { Object.new }
          let(:id) { 'name' }
          let(:max) { 256 }
          let(:nested) { false }
          let(:value) { 'mars' }
          let(:line) { 2 }
          let(:lines) do
            field.findings.map { |found| [found.line, found.text] }
          end

          before do
            stub(doc).nested?(id) { nested }
            stub(doc).value(id) { value }
            stub(doc).line(id) { line }
          end

          context 'with a value' do
            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with an empty value' do
            let(:value) { '' }

            it 'reports it as missing at line 1' do
              expect(lines).to eq([[1, 'name missing']])
            end
          end

          context 'with a description that is empty' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { '' }

            it 'reports it as missing' do
              expect(lines).to eq([[1, 'description missing']])
            end
          end

          context 'with a value that is a number' do
            let(:value) { '42' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a value of accented characters' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { 'sól' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a name that is a list' do
            let(:nested) { true }
            let(:value) { '' }

            it 'reports it as not a string at its line' do
              expect(lines).to eq([[2, 'name is not a string']])
            end
          end

          context 'with a description that is a map' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:nested) { true }
            let(:value) { '' }
            let(:line) { 3 }

            it 'reports it as not a string at its line' do
              expect(lines).to eq([[3, 'description is not a string']])
            end
          end

          context 'with a name of 256 characters' do
            let(:value) { 'mars' * 64 }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a name of 257 characters' do
            let(:value) { "#{'mars' * 64}s" }

            it 'reports it over the limit' do
              expect(lines).to eq([[2, 'name 257 > 256']])
            end
          end

          context 'with a name of 65 characters in a skill' do
            let(:max) { 64 }
            let(:value) { "#{'mars' * 16}s" }

            it 'reports it over the limit' do
              expect(lines).to eq([[2, 'name 65 > 64']])
            end
          end

          context 'with a name of 257 characters at line 3' do
            let(:value) { 'a' * 257 }
            let(:line) { 3 }

            it 'reports it at its line' do
              expect(lines).to eq([[3, 'name 257 > 256']])
            end
          end

          context 'with a description of 1024 characters' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { 'moon' * 256 }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a description of 1025 characters' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { "#{'moon' * 256}s" }
            let(:line) { 3 }

            it 'reports it over the limit' do
              expect(lines).to eq([[3, 'description 1025 > 1024']])
            end
          end

          context 'with a description of 1100 characters in a skill' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { 'd' * 1100 }
            let(:line) { 3 }

            it 'reports it over the limit' do
              expect(lines).to eq([[3, 'description 1100 > 1024']])
            end
          end

          context 'with a description of accented characters' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { 'é' * 1025 }
            let(:line) { 3 }

            it 'counts each accented character as one' do
              expect(lines).to eq([[3, 'description 1025 > 1024']])
            end
          end

          context 'with a description of 1024 emoji' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { '😀' * 1024 }

            it 'counts each emoji as one character' do
              expect(lines).to eq([])
            end
          end

          context 'with a description of 1025 emoji' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { '😀' * 1025 }
            let(:line) { 3 }

            it 'counts each emoji as one character over the limit' do
              expect(lines).to eq([[3, 'description 1025 > 1024']])
            end
          end

          context 'with a block description of two lines' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { "mars\nmoon" }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a quoted description with a colon' do
            let(:id) { 'description' }
            let(:max) { 1024 }
            let(:value) { 'mars: moon' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end
        end
      end
    end
  end
end
