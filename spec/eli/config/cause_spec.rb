module Eli
  module Config
    RSpec.describe Cause do
      subject(:words) { described_class.of(errno) }

      context 'with a dead link' do
        let(:errno) { Errno.const_get(:ELOOP).new.errno }

        it('gives its words') { expect(words).to eq('its link is dead') }
      end

      context 'with a name too long' do
        let(:errno) { Errno.const_get(:ENAMETOOLONG).new.errno }

        it('gives its words') do
          expect(words).to eq('it has a name too long for a file')
        end
      end

      context 'with no access' do
        let(:errno) { Errno.const_get(:EACCES).new.errno }

        it('says to check its permissions') do
          expect(words).to eq('check its permissions')
        end
      end

      context 'with no permission' do
        let(:errno) { Errno.const_get(:EPERM).new.errno }

        it('says to check its permissions') do
          expect(words).to eq('check its permissions')
        end
      end

      context 'with a file that is not there' do
        let(:errno) { Errno.const_get(:ENOENT).new.errno }

        it('says to check the disk') { expect(words).to eq('check the disk') }
      end

      context 'with no error' do
        let(:errno) { nil }

        it('says to check its permissions') do
          expect(words).to eq('check its permissions')
        end
      end
    end
  end
end
