require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Scope do
        let(:none) { [] }
        let(:locked_dir) { ['moon/locked'] }
        let(:cell) { ['moon/cell/locked'] }

        def locked(folder: 'moon/sol', rel: 'CLAUDE.local.{name}.md')
          described_class.new(folder, rel).locked
        end

        def dir(path, readable: true)
          stub(described_class::Disk).directory?(path) { true }
          stub(described_class::Disk).readable?(path) { readable }
        end

        def gone(path) = stub(described_class::Disk).directory?(path) { false }

        before do
          dir('moon/locked/.', readable: false)
          dir('moon/cell/locked', readable: false)
          dir('moon/listed/.')
          gone('moon/gone/.')
          gone("moon/nova/sub\0/CLAUDE.local.{name}.md")
        end

        {
          'a folder that cannot be listed is locked' =>
            [{ folder: 'moon/locked' }, :locked_dir],
          'a row in a subfolder that cannot be listed is locked by it' =>
            [{ folder: 'moon', rel: 'cell/locked/{name}.md' }, :cell],
          'a folder that is not there is not locked' =>
            [{ folder: 'moon/gone' }, :none],
          'a listed folder is not locked' =>
            [{ folder: 'moon/listed' }, :none],
          'gives no lock for a row whose folder has a null byte' =>
            [
              { folder: 'moon/nova', rel: "sub\0/CLAUDE.local.{name}.md" },
              :none
            ],
          'a home row gives no lock' =>
            [{ rel: '~/L-{name}.md' }, :none]
        }.each do |name, (input, want)|
          it(name) do
            expect(locked(**input)).to eq(public_send(want))
          end
        end
      end
    end
  end
end
