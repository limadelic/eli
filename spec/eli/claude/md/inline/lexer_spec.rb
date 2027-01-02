require_relative '../../../../spec_helper'

module Eli
  module Claude
    module Md
      RSpec.describe Inline::Lexer do
        def tokens(text) = described_class.new(text).tokens

        {
          'gives plain text as a text token' =>
            ['mars', [[:text, 'mars']]],
          'gives a code span as a code token' =>
            ['`mars`', [[:code, 'mars']]],
          'gives a link with its offset from the whole text' =>
            [
              'mars [moon](sol)',
              [[:text, 'mars '], [:link, [[:text, 'moon']], nil, 5]]
            ],
          'gives emphasis inside emphasis as nested wraps' =>
            ['*_a_*', [[:wrap, [[:wrap, [[:text, 'a']]]]]]]
        }.each do |title, (text, want)|
          it(title) { expect(tokens(text)).to eq(want) }
        end
      end
    end
  end
end
