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

          it 'matches no word' do
            expect(hit?('the count is x')).to be(false)
          end
        end

        context 'with a float' do
          let(:key) { '"the cost is {float}"' }

          it 'matches a float' do
            expect(hit?('the cost is 2.5')).to be(true)
          end

          it 'matches no word' do
            expect(hit?('the cost is x')).to be(false)
          end
        end

        context 'with a word and an anonymous parameter' do
          let(:key) { '"{word} is {} ok"' }

          it 'matches a word' do
            expect(hit?('x is a ok')).to be(true)
          end
        end

        context 'with an optional part' do
          let(:key) { '"it(s) ok"' }

          it 'matches it without s' do
            expect(hit?('it ok')).to be(true)
          end

          it 'matches it with s' do
            expect(hit?('its ok')).to be(true)
          end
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

          it 'matches the page without a' do
            expect(hit?('page')).to be(true)
          end

          it 'matches no other word' do
            expect(hit?('x page')).to be(false)
          end
        end

        context 'with an optional part in an alternation' do
          let(:key) { '"item(s)/thing"' }

          it 'matches items' do
            expect(hit?('items')).to be(true)
          end

          it 'matches no things' do
            expect(hit?('things')).to be(false)
          end
        end

        context 'with one of two words' do
          let(:key) { '"a/b"' }

          it 'matches the first' do
            expect(hit?('a')).to be(true)
          end

          it 'matches no third' do
            expect(hit?('c')).to be(false)
          end
        end

        context 'with a dot' do
          let(:key) { '"a.b"' }

          it 'matches no other char' do
            expect(hit?('axb')).to be(false)
          end
        end

        context 'with an escaped paren' do
          let(:key) { '"a\\(b\\)"' }

          it 'matches the paren text' do
            expect(hit?('a(b)')).to be(true)
          end

          it 'matches no text without parens' do
            expect(hit?('ab')).to be(false)
          end
        end

        context 'with an escaped slash' do
          let(:key) { '"a\\/b"' }

          it 'matches the slash text' do
            expect(hit?('a/b')).to be(true)
          end

          it 'matches no a' do
            expect(hit?('a')).to be(false)
          end
        end

        context 'with an escaped brace' do
          let(:key) { '"\\{x}"' }

          it 'matches the brace text' do
            expect(hit?('{x}')).to be(true)
          end
        end

        context 'with a regex with a flag' do
          let(:key) { '/the output is (.+)$/i' }

          it 'matches in any case' do
            expect(hit?('THE OUTPUT IS ok')).to be(true)
          end
        end

        context 'with a regex without a flag' do
          let(:key) { 'x' }

          it 'matches in the middle' do
            expect(hit?('a x b')).to be(true)
          end
        end

        context 'with a regex whose body starts with a quote' do
          let(:key) { '/"x"/' }

          it 'matches the quoted text' do
            expect(hit?('"x"')).to be(true)
          end

          it 'matches no plain x' do
            expect(hit?('x')).to be(false)
          end
        end

        context 'with a regex whose body starts with a slash' do
          let(:key) { '//x/i/' }

          it 'matches the slashed text' do
            expect(hit?('/x/i')).to be(true)
          end

          it 'matches no text in other case' do
            expect(hit?('/X/I')).to be(false)
          end
        end
      end
    end
  end
end
