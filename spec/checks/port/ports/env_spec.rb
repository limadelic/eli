require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'env' }

        context 'env finds with no Adapters' do
          {
            'ENV fetch' => ['ENV.fetch(x)', 'ENV.fetch'],
            'ENV index' => ["ENV['X']", 'ENV.[]'],
            'ENV as value' => ['run(env: ENV)', 'ENV']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'env accepts with no Adapters' do
          {
            'injected env' => '@env.fetch(x)',
            'string' => "'ENV.fetch(x)'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
