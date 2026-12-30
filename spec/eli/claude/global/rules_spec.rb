module Eli
  module Claude
    module Global
      RSpec.describe Rules do
        it('answers a whole check by its id') do
          expect(described_class.check('lines').whole?).to be(true)
        end

        it('answers a check per region by its id') do
          expect(described_class.check('bullets').whole?).to be(false)
        end

        it('raises for an id that is no check') do
          expect { described_class.check('moons') }.to raise_error(KeyError)
        end
      end
    end
  end
end
