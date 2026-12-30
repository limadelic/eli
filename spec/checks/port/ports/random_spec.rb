require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'random' }

        context 'random finds with no Adapters' do
          {
            'SecureRandom hex' => ['SecureRandom.hex(8)', 'SecureRandom.hex'],
            'Random new' => ['Random.new(x)', 'Random.new'],
            'Random rand' => ['Random.rand(x)', 'Random.rand'],
            'bare rand' => ['rand(3)', 'rand'],
            'bare srand' => ['srand(1)', 'srand'],
            'Kernel rand' => ['Kernel.rand(3)', 'Kernel.rand'],
            'Kernel srand' => ['Kernel.srand(1)', 'Kernel.srand'],
            'sample' => ['x.sample', 'x.sample'],
            'shuffle' => ['x.shuffle', 'x.shuffle'],
            'sample with other args' => ['x.sample(2)', 'x.sample'],
            'Random Formatter' =>
              ['Random::Formatter.hex(x)', 'Random::Formatter.hex']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'random accepts with no Adapters' do
          {
            'seeded sample' => 'x.sample(random: r)',
            'seeded shuffle' => 'x.shuffle(2, random: r)',
            'other rand' => 'x.rand(3)',
            'injected random' => '@random.rand(3)',
            'string' => "'rand(3)'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
