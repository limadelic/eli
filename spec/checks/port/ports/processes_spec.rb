require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'processes' }

        context 'processes finds with no Adapters' do
          {
            'bare fork' => ['fork', 'fork'],
            'Process fork' => ['Process.fork', 'Process.fork'],
            'Process pid' => ['Process.pid', 'Process.pid'],
            'Process kill' => ['Process.kill(x, y)', 'Process.kill'],
            'Process wait' => ['Process.wait', 'Process.wait'],
            'Process detach' => ['Process.detach(x)', 'Process.detach'],
            'Process getpgrp' => ['Process.getpgrp', 'Process.getpgrp'],
            'Process getpgid' => ['Process.getpgid(x)', 'Process.getpgid'],
            'Process value getpgrp' =>
              ['def go(pr: Process); @pr.getpgrp; end', 'Process'],
            'bare trap' => ['trap(x) { y }', 'trap'],
            'Signal trap' => ['Signal.trap(x) { y }', 'Signal.trap'],
            'bare at_exit' => ['at_exit { x }', 'at_exit'],
            'IO pipe' => ['IO.pipe', 'IO.pipe'],
            'pid gvar' => ['$$', '$$']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'processes accepts with no Adapters' do
          {
            'Process respond_to' => 'Process.respond_to?(x)',
            'Process singleton_class' => 'Process.singleton_class',
            'Process method' => 'Process.method(x)',
            'Process methods' => 'Process.methods',
            'Process inspect' => 'Process.inspect',
            'Process constant' => 'Process::CLOCK_MONOTONIC',
            'string' => "'Process.pid'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'processes leaves commands and clock calls to their ports' do
          let(:cop_config) { { 'Ports' => ['processes'] } }

          {
            'Process spawn' => 'Process.spawn(x)',
            'Process exec' => 'Process.exec(x)',
            'Process clock' => 'Process.clock_gettime(x)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
