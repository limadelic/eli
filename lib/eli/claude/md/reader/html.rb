module Eli
  module Claude
    module Md
      module Reader
        module Html
          BLOCK = %w[
            address article aside base basefont blockquote body caption
            center col colgroup dd details dialog dir div dl dt fieldset
            figcaption figure footer form frame frameset h1 h2 h3 h4 h5 h6
            head header hr html iframe legend li link main menu menuitem
            nav noframes ol optgroup option p param search section summary
            table tbody td tfoot th thead title tr track ul
          ].join('|')

          PAIRS = [
            [%r{\A {0,3}<!--}, /-->/],
            [
              %r{\A {0,3}<(?:script|pre|style|textarea)(?=[ \t>]|\z)}i,
              %r{</(?:script|pre|style|textarea)>}i
            ],
            [%r{\A {0,3}</?(?:#{BLOCK})(?=[ \t/>]|\z)}i, /\A[ \t]*\z/],
            [
              %r{\A {0,3}</?[A-Za-z][A-Za-z0-9-]*(?:\s[^<>]*)?/?>[ \t]*\z},
              /\A[ \t]*\z/
            ]
          ].freeze

          def self.find(line, paragraph = false)
            PAIRS.take(paragraph ? 3 : 4).find { |open, _| open.match?(line) }
          end
        end
      end
    end
  end
end
