module Eli
  module Cukes
    module Dsl
      RSpec.describe Scan do
        def scan(code) = described_class.new('a.rb', code).definitions

        it('gives the line of a step') do
          expect(scan("x\nGiven('a') { }").first.line).to eq(2)
        end

        it('gives the file of a step') do
          expect(scan("Given('a') { }").first.file).to eq('a.rb')
        end

        it('gives a string pattern in quotes') do
          expect(scan("Given('a') { }").first.pattern).to eq('"a"')
        end

        it('gives a string pattern as plain') do
          expect(scan("Given('a') { }").first.plain).to eq(true)
        end

        it('gives a regex pattern without slashes') do
          expect(scan('When(/^a (.+)$/) { }').first.pattern).to eq('^a (.+)$')
        end

        it('keeps the flags of a regex') do
          expect(scan('When(/a/i) { }').first.pattern).to eq('/a/i')
        end

        it('gives a name as its source and not plain') do
          expect(scan('Then(name) { }').first.plain).to eq(false)
        end

        it('finds a step in a block') do
          expect(scan("describe do\n  And('b') { }\nend").size).to eq(1)
        end

        it('skips a call with a receiver') do
          expect(scan("x.Given('a') { }")).to eq([])
        end

        it('skips a call with one argument and no block') do
          expect(scan("Given('a')")).to eq([])
        end

        it('skips a call with no argument') do
          expect(scan('Given do end')).to eq([])
        end
      end
    end
  end
end
