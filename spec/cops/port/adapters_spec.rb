require_relative '../../support/port_cop'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port cop'

        let(:port) { 'commands' }

        context 'with an adapter of commands' do
          let(:cop_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
          end
          let(:file) { 'lib/eli/git.rb' }

          {
            'adapter Open3 call' => 'Open3.capture2e(x)',
            'adapter backticks' => '`ls`',
            'adapter Kernel value' => 'run(sh: Kernel)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with a glob adapter of commands' do
          let(:cop_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/**/*.rb'] } }
          end
          let(:file) { 'lib/eli/x/git.rb' }

          it('frees the file') { expect(found('IO.popen(x)')).to eq([]) }
        end

        context 'with two files in lib for one port' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli/git.rb', 'lib/eli/hub.rb']
              }
            }
          end
          let(:source) { 'Open3.capture2e(x)' }

          context 'in the first file' do
            let(:file) { 'lib/eli/git.rb' }

            it('frees it') { expect(found(source)).to eq([]) }
          end

          context 'in the second file' do
            let(:file) { 'lib/eli/hub.rb' }

            it('flags it') do
              expect(found(source)).to eq(msgs('Open3.capture2e'))
            end
          end
        end

        context 'with a spec beside the adapter in lib' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli/git.rb', 'spec/eli/git_spec.rb']
              }
            }
          end
          let(:file) { 'spec/eli/git_spec.rb' }

          it('frees it') { expect(found('Open3.capture2e(x)')).to eq([]) }
        end

        context 'with an adapter in another file' do
          let(:cop_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
          end
          let(:source) { 'Open3.capture2e(x)' }

          it('flags it') do
            expect(found(source)).to eq(msgs('Open3.capture2e'))
          end
        end

        context 'with an unknown port in Adapters' do
          let(:cop_config) do
            { 'Adapters' => { 'mars' => ['lib/eli/git.rb'] } }
          end
          let(:file) { 'lib/eli/git.rb' }
          let(:source) { 'Open3.capture2e(x)' }

          it('flags it') do
            expect(found(source)).to eq(msgs('Open3.capture2e'))
          end
        end

        context 'with a disk adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'disk' => ['lib/eli/disk.rb'] } }
          end
          let(:file) { 'lib/eli/disk.rb' }

          it('frees the file') { expect(found('File.read(x)')).to eq([]) }
        end

        context 'with a terminal adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'terminal' => ['lib/eli.rb'] } }
          end

          it('frees the file') { expect(found('puts(x)')).to eq([]) }
        end

        context 'with a clock adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'clock' => ['lib/eli.rb'] } }
          end

          it('frees the file') { expect(found('sleep(1)')).to eq([]) }
        end
      end
    end
  end
end
