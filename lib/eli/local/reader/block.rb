module Eli
  module Local
    module Reader
      class Block < Struct.new(
        :kind, :line, :text, :depth, :mark, :shown,
        :children, keyword_init: true
      )
        def plain
          [own, *Array(children).map(&:plain)].join(' ')
        end

        def label
          Text.trim_end("#{'#' * depth} #{Inline.words(text)}")
        end

        private

        def own
          case kind
          when :para, :heading then Inline.plain(text)
          when :code, :html then text
          else ''
          end
        end
      end
    end
  end
end
