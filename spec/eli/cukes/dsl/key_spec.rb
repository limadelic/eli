module Eli
  module Cukes
    module Dsl
      RSpec.describe Key do
        subject(:rx) { described_class.new(key).regexp }

        def hit?(text) = rx.match?(text)

        context 'with a string with a parameter' do
          let(:key) { '"the page shows {string}"' }

          it 'matches a text in double quotes' do
            expect(hit?('the page shows "hi"')).to be(true)
          end

          it 'matches a text in single quotes' do
            expect(hit?("the page shows 'hi'")).to be(true)
          end

          it 'matches no text after the end' do
            expect(hit?('the page shows "hi" now')).to be(false)
          end
        end

        context 'with an int' do
          let(:key) { '"the count is {int}"' }

          it 'matches a negative int' do
            expect(hit?('the count is -3')).to be(true)
          end

          it('matches no word') { expect(hit?('the count is x')).to be(false) }
        end

        context 'with a float' do
          let(:key) { '"the cost is {float}"' }

          it('matches a float') { expect(hit?('the cost is 2.5')).to be(true) }

          it('matches no word') { expect(hit?('the cost is x')).to be(false) }
        end

        context 'with a word and an anonymous parameter' do
          let(:key) { '"{word} is {} ok"' }

          it('matches a word') { expect(hit?('x is a ok')).to be(true) }
        end

        context 'with an optional part' do
          let(:key) { '"it(s) ok"' }

          it('matches it without s') { expect(hit?('it ok')).to be(true) }

          it('matches it with s') { expect(hit?('its ok')).to be(true) }
        end

        context 'with an optional text inside a word' do
          let(:key) { '"the box(es) is red"' }

          it 'matches the plural' do
            expect(hit?('the boxes is red')).to be(true)
          end

          it 'matches no other word' do
            expect(hit?('the boxer is red')).to be(false)
          end
        end

        context 'with an optional text with a space' do
          let(:key) { '"(a )page"' }

          it('matches the page without a') { expect(hit?('page')).to be(true) }

          it('matches no other word') { expect(hit?('x page')).to be(false) }
        end

        context 'with an optional part in an alternation' do
          let(:key) { '"item(s)/thing"' }

          it('matches items') { expect(hit?('items')).to be(true) }

          it('matches no things') { expect(hit?('things')).to be(false) }
        end

        context 'with one of two words' do
          let(:key) { '"a/b"' }

          it('matches the first') { expect(hit?('a')).to be(true) }

          it('matches no third') { expect(hit?('c')).to be(false) }
        end

        context 'with a dot' do
          let(:key) { '"a.b"' }

          it('matches no other char') { expect(hit?('axb')).to be(false) }
        end

        context 'with an escaped paren' do
          let(:key) { '"a\\(b\\)"' }

          it('matches the paren text') { expect(hit?('a(b)')).to be(true) }

          it 'matches no text without parens' do
            expect(hit?('ab')).to be(false)
          end
        end

        context 'with an escaped slash' do
          let(:key) { '"a\\/b"' }

          it('matches the slash text') { expect(hit?('a/b')).to be(true) }

          it('matches no a') { expect(hit?('a')).to be(false) }
        end

        context 'with an escaped brace' do
          let(:key) { '"\\{x}"' }

          it('matches the brace text') { expect(hit?('{x}')).to be(true) }
        end

        context 'with a regex with a flag' do
          let(:key) { '/the output is (.+)$/i' }

          it 'matches in any case' do
            expect(hit?('THE OUTPUT IS ok')).to be(true)
          end
        end

        context 'with a regex without a flag' do
          let(:key) { 'x' }

          it('matches in the middle') { expect(hit?('a x b')).to be(true) }
        end

        context 'with a regex whose body starts with a quote' do
          let(:key) { '/"x"/' }

          it('matches the quoted text') { expect(hit?('"x"')).to be(true) }

          it('matches no plain x') { expect(hit?('x')).to be(false) }
        end

        context 'with a regex whose body starts with a slash' do
          let(:key) { '//x/i/' }

          it('matches the slashed text') { expect(hit?('/x/i')).to be(true) }

          it 'matches no text in other case' do
            expect(hit?('/X/I')).to be(false)
          end
        end
      end
    end
  end
end
