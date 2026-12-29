require_relative '../../support/port_cop'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port cop'

        let(:port) { 'commands' }

        context 'taken Kernel for two ports' do
          let(:source) { 'def go(sh: Kernel); @sh.sleep(1); @sh.exit; end' }
          let(:offense) do
            'terminal and clock port: Kernel outside its adapter.'
          end

          it('one offense for all ports') do
            expect(found(source)).to eq([offense])
          end

          context 'with an adapter of both ports' do
            let(:cop_config) do
              {
                'Adapters' => {
                  'terminal' => ['lib/eli/cli.rb'],
                  'clock' => ['lib/eli/cli.rb']
                }
              }
            end

            it('frees the file') { expect(found(source)).to eq([]) }
          end
        end

        context 'taken Kernel with calls of no port' do
          let(:source) { 'def go(sh: Kernel); @sh.foo(x); end' }
          let(:offense) { 'commands port: Kernel outside its adapter.' }

          it('falls back to commands') do
            expect(found(source)).to eq([offense])
          end
        end

        context 'with Ports of only commands' do
          let(:cop_config) { { 'Ports' => ['commands'] } }

          it('reports commands') do
            expect(found('system(x)')).to eq(msgs('system'))
          end

          it('skips a clock call') { expect(found('sleep(1)')).to eq([]) }

          it('skips a clock value') do
            expect(found('run(clock: Time)')).to eq([])
          end

          {
            'skips a taken Kernel of clock' =>
              'def go(sh: Kernel); @sh.sleep(1); end',
            'skips a taken Kernel of two off ports' =>
              'def go(sh: Kernel); @sh.sleep(1); @sh.exit; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with a blank Ports' do
          let(:cop_config) { { 'Ports' => nil } }
          let(:offense) { 'clock port: sleep outside its adapter.' }

          it('reports commands') do
            expect(found('system(x)')).to eq(msgs('system'))
          end

          it('reports clock') { expect(found('sleep(1)')).to eq([offense]) }
        end
      end
    end
  end
end
