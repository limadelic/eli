require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'clock' }

        context 'clock finds with no Adapters' do
          {
            'Time now' => ['Time.now', 'Time.now'],
            'Time new bare' => ['Time.new', 'Time.new'],
            'Date today' => ['Date.today', 'Date.today'],
            'DateTime now' => ['DateTime.now', 'DateTime.now'],
            'bare sleep' => ['sleep(1)', 'sleep'],
            'self sleep' => ['self.sleep(1)', 'self.sleep'],
            'Kernel sleep' => ['Kernel.sleep(1)', 'Kernel.sleep'],
            'Process clock' =>
              ['Process.clock_gettime(x)', 'Process.clock_gettime'],
            'Timeout timeout' => ['Timeout.timeout(1)', 'Timeout.timeout'],
            'Kernel safe sleep' => ['Kernel&.sleep(1)', 'Kernel.sleep'],
            'Kernel value safe sleep' =>
              ['def go(sh: Kernel); @sh&.sleep(1); end', 'Kernel'],
            'Kernel local safe sleep' =>
              ['def go(sh: Kernel); sh&.sleep(1); end', 'Kernel'],
            'Kernel in a local' => ['sh = Kernel; sh.sleep(1)', 'Kernel'],
            'Kernel in an ivar' => ['@sh = Kernel; @sh.sleep(1)', 'Kernel'],
            'Time in a local' => ['clock = Time; clock.now', 'Time'],
            'Time as value' => ['run(clock: Time)', 'Time'],
            'Date as value' => ['run(clock: Date)', 'Date'],
            'DateTime as value' => ['run(clock: DateTime)', 'DateTime'],
            'Kernel value sleeps' =>
              ['def go(sh: Kernel); @sh.sleep(1); end', 'Kernel'],
            'Kernel value sleeps through ivar' =>
              [
                'def go(sh: Kernel); @clock = sh; @clock.sleep(1); end',
                'Kernel'
              ],
            'Process value clock' =>
              ['def go(pr: Process); @pr.clock_gettime(x); end', 'Process']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'clock accepts with no Adapters' do
          {
            'Time at' => 'Time.at(x)',
            'Time parse' => 'Time.parse(x)',
            'Time new with args' => 'Time.new(2020, 1, 1)',
            'Time local' => 'Time.local(2020)',
            'Date new' => 'Date.new(2020)',
            'Date parse' => 'Date.parse(x)',
            'injected sleep' => '@clock.sleep(1)',
            'is_a Time' => 'x.is_a?(Time)',
            'Time in a list' => 'run(classes: [Date, Time])',
            'own def sleep' => 'def sleep(x); end; sleep(x)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
