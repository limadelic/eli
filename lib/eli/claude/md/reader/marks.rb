module Eli
  module Claude
    module Md
      module Reader
        module Marks
          BLANK = /\A[ \t]*\z/
          INDENT = /\A {4}/
          FENCE = /\A {0,3}(`{3,}(?=[^`]*\z)|~{3,})/
          CLOSE = /\A {0,3}(`{3,}|~{3,})[ \t]*\z/
          ATX = /\A {0,3}([#]{1,6})(?=[ \t]|\z)(.*)\z/
          CLOSING = /(\A|[ \t]+)#+[ \t]*\z/
          RULE = /\A {0,3}([-*_])(?:[ \t]*\1){2,}[ \t]*\z/
          UNDERLINE = /\A {0,3}(=+|-+)[ \t]*\z/
          QUOTE = /\A {0,3}>/
          QUOTE_MARK = /\A {0,3}> ?/
          ITEM = /\A( {0,3})([-*+]|\d{1,9}[.)])(?=[ \t]|\z)/
          BULLET = /\A[-*+]\z/
          ORDERED_ONE = /\A1[.)]\z/

          def self.closes?(line, run)
            mark = CLOSE.match(line)
            mark && mark[1][0] == run[0] && mark[1].size >= run.size
          end
        end
      end
    end
  end
end
