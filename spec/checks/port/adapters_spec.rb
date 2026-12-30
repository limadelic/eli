require_relative '../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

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

          it('says nothing') { expect(found('x = 1')).to eq([]) }
        end

        context 'with a plain adapter in a folder of lib' do
          let(:cop_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/x/git.rb'] } }
          end
          let(:file) { 'lib/eli/x/git.rb' }

          it('frees the file') { expect(found('IO.popen(x)')).to eq([]) }
        end

        context 'with a glob in lib for one port' do
          let(:cop_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/**/*.rb'] } }
          end
          let(:file) { 'lib/eli/x/git.rb' }
          let(:glob) { 'port commands has a glob in lib, name one file' }

          it('flags the file') do
            expect(found('IO.popen(x)')).to eq([glob, *msgs('IO.popen')])
          end
        end

        context 'with a plain file after a glob in lib' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli/**/*.rb', 'lib/eli/git.rb']
              }
            }
          end
          let(:glob) { 'port commands has a glob in lib, name one file' }

          context 'in the plain file' do
            let(:file) { 'lib/eli/git.rb' }

            it('frees it') { expect(found('Open3.capture2e(x)')).to eq([]) }
          end

          context 'in a file the glob covers' do
            let(:file) { 'lib/eli/hub.rb' }

            it('says it') { expect(found('x = 1')).to eq([glob]) }
          end
        end

        context 'with a plain file before a glob in lib' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli/git.rb', 'lib/eli/**/*.rb']
              }
            }
          end
          let(:file) { 'lib/eli/git.rb' }

          it('frees it') { expect(found('Open3.capture2e(x)')).to eq([]) }
          it('says nothing') { expect(found('x = 1')).to eq([]) }
        end

        context 'with two plain files and a glob over them' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => [
                  'lib/eli/git.rb', 'lib/eli/hub.rb', 'lib/eli/**/*.rb'
                ]
              }
            }
          end
          let(:file) { 'lib/eli/hub.rb' }
          let(:dup) { 'port commands has two adapters in lib, keep one' }

          it('says it only') { expect(found('x = 1')).to eq([dup]) }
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

          let(:dup) { 'port commands has two adapters in lib, keep one' }

          context 'in the first file' do
            let(:file) { 'lib/eli/git.rb' }

            it('frees it') { expect(found(source)).to eq([]) }
            it('says nothing') { expect(found('x = 1')).to eq([]) }
          end

          context 'in the second file' do
            let(:file) { 'lib/eli/hub.rb' }

            it('flags it') do
              expect(found(source)).to eq([dup, *msgs('Open3.capture2e')])
            end

            it('says it') { expect(found('x = 1')).to eq([dup]) }
            it('says it in an empty file') { expect(found('')).to eq([dup]) }
          end

          context 'in a file no port lists' do
            let(:file) { 'lib/eli/other.rb' }

            it('says nothing') { expect(found('x = 1')).to eq([]) }
          end
        end

        context 'with the second file of one port first of another' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli.rb'],
                'disk' => ['lib/eli/disk.rb', 'lib/eli.rb']
              }
            }
          end
          let(:file) { 'lib/eli.rb' }
          let(:dup) { 'port disk has two adapters in lib, keep one' }

          it('says it for the second port') do
            expect(found('x = 1')).to eq([dup])
          end
        end

        context 'with the same first file for two ports' do
          let(:cop_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli.rb', 'lib/eli/a.rb'],
                'disk' => ['lib/eli.rb', 'lib/eli/b.rb']
              }
            }
          end
          let(:file) { 'lib/eli.rb' }

          it('says nothing') { expect(found('x = 1')).to eq([]) }
        end

        context 'with two files in lib of an unknown port' do
          let(:cop_config) do
            { 'Adapters' => { 'mars' => ['lib/eli/a.rb', 'lib/eli/b.rb'] } }
          end
          let(:file) { 'lib/eli/b.rb' }
          let(:dup) { 'port mars has two adapters in lib, keep one' }

          it('says it') { expect(found('x = 1')).to eq([dup]) }
        end

        context 'with a glob in lib of an unknown port' do
          let(:cop_config) do
            { 'Adapters' => { 'mars' => ['lib/eli/**/*.rb'] } }
          end
          let(:file) { 'lib/eli/x/a.rb' }
          let(:glob) { 'port mars has a glob in lib, name one file' }

          it('says it') { expect(found('x = 1')).to eq([glob]) }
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
