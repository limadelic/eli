# frozen_string_literal: true

require_relative '../../../features/support/fixtures'

RSpec.describe Fixtures do
  describe '.find' do
    let(:file) { File.join(Fixtures::FEATURES, 'lint/body/steps.feature') }
    let(:hit) { File.join(Fixtures::DIR, 'lint/md/agent/cases/steps') }

    before do
      stub(File).exist? { false }
      stub(Dir).glob(File.join(Fixtures::DIR, 'lint', '**', 'steps')) { [hit] }
    end

    it 'scans from the top folder of the stem' do
      expect(Fixtures.find('steps', file, false)).to eq(hit)
    end
  end

  describe '.find climbing the parents of the stem' do
    let(:file) { File.join(Fixtures::FEATURES, 'lint/md/skill.feature') }
    let(:hit) { File.join(Fixtures::DIR, 'lint/moon') }

    before do
      stub(File).exist? { |path| path == hit }
      stub(Dir).glob { [] }
    end

    it 'finds the local tag in the top folder of the stem' do
      expect(Fixtures.find('moon', file, true)).to eq(hit)
    end
  end
end
