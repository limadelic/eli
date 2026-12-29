module Eli
  module Claude
    module Md
      RSpec.describe Blocks::Inline do
        def plain(text) = described_class.plain(text)

        def words(text) = described_class.words(text)

        def seconds(text)
          started = Time.now
          plain(text)
          Time.now - started
        end

        {
          'gives the plain words of emphasis' => ['*mars* moon', 'mars moon'],
          'gives the plain words of bold' => ['**mars** moon', 'mars moon'],
          'gives the words of a code span' => ['`mars`', 'mars'],
          'gives the text of a link' => ['[mars](moon)', 'mars'],
          'counts all the characters of a target with two words' =>
            ['[text](two words)', '[text](two words)'],
          'gives the text of a link with a title' =>
            ['[mars](moon.md "title")', 'mars'],
          'gives the text of a link with a single quoted title' =>
            ["[mars](moon.md 'title')", 'mars'],
          'gives the text of a link with a parenthesis title' =>
            ['[mars](moon.md (title))', 'mars'],
          'gives the text of a link to a target in angle brackets' =>
            ['[mars](<two words.md>)', 'mars'],
          'gives the text of a link with an empty target' =>
            ['[mars]()', 'mars'],
          'counts all the characters of a target with one bracket pair' =>
            ['[mars](moon(sol).md)', '[mars](moon(sol).md)'],
          'gives no words for an image' => ['![mars](moon)', ''],
          'reads an entity as its character' =>
            ['mars &amp; moon', 'mars & moon'],
          'keeps the stars of a call that are no emphasis' =>
            ['call foo(*args, **kwargs) now', 'call foo(*args, **kwargs) now'],
          'drops the two single stars of a pair of globs' =>
            [
              'run rm src/*.rb and src/**/*.js',
              'run rm src/.rb and src/**/.js'
            ],
          'keeps a star that opens no emphasis' =>
            ['mars *moon sol*', 'mars moon sol'],
          'closes a star emphasis before a letter' =>
            ['*mars*moon', 'marsmoon'],
          'keeps a bracket that opens no link after accents' =>
            ['é [mars moon', 'é [mars moon'],
          'gives the words of a link label with brackets' =>
            ['[a [b] c](d) e', 'a [b] c e'],
          'keeps a strong run with no spaces as its marks' =>
            ['__a__b', '__a__b'],
          'turns a backslash line break into a space' => ["z\\\nw", 'z w'],
          'keeps an escaped star as its character' => ['\\*mars\\*', '*mars*'],
          'keeps an escaped brace as its character' => ['\\{mars\\}', '{mars}'],
          'gives the code of a double tick span' => ['``a`b``', 'a`b'],
          'keeps the ticks of a run that closes no span' =>
            ['``a```', '``a```'],
          'keeps a single tick that is not closed' =>
            ['`mars moon', '`mars moon'],
          'reads a decimal entity of six digits' => ['&#128512;', '😀'],
          'reads a hex entity of five digits' => ['&#x1F600;', '😀'],
          'reads a named entity of four letters' => ['&quot;', '"'],
          'reads the scheme of an autolink' => ['<mars:moon>', 'mars:moon'],
          'keeps an html tag as it is' =>
            ['<a href="&amp;">', '<a href="&amp;">'],
          'keeps a star with a space before it as its mark' =>
            ['mars * moon*', 'mars * moon*'],
          'reads the longest scheme of an autolink' =>
            ['<' + 'a' + 'b' * 31 + ':x>', 'a' + 'b' * 31 + ':x'],
          'keeps the brackets of a scheme one character too long' =>
            ['<' + 'a' + 'b' * 32 + ':x>', '<' + 'a' + 'b' * 32 + ':x>'],
          'closes a star emphasis inside a word' => ['foo*bar*', 'foobar'],
          'keeps an underscore inside a word as its mark' =>
            ['foo_bar_', 'foo_bar_']
        }.each do |title, (text, want)|
          it(title) { expect(plain(text)).to eq(want) }
        end

        {
          'gives the label words without the emphasis' =>
            ['**mars** [moon](sol)', ' ']
        }.each do |title, (text, want)|
          it(title) { expect(words(text)).to eq(want) }
        end

        {
          'reads a line of many stars and underscores fast' =>
            ['*_' * 20_000, 5],
          'reads a line of many stars fast' => ['*a ' * 10_000, 5],
          'reads a line of many plain words fast' =>
            ['mars moon sol ' * 200_000, 1]
        }.each do |title, (text, limit)|
          it(title) { expect(seconds(text)).to be < limit }
        end

        context 'with a link in two emphasis marks' do
          let(:text) { '*_[a](b)_*' }
          let(:got) { described_class.targets(text) }

          it('gives the offset from the whole text') do
            expect(got).to eq([['b', 2]])
          end
        end
      end
    end
  end
end
