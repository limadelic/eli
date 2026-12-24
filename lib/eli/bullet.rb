module Eli
  class Bullet
    attr_reader :line, :mark, :depth

    def initialize(line, mark, depth, text)
      @line = line
      @mark = mark
      @depth = depth
      @parts = [text]
    end

    def add(text)
      @parts << text
    end

    def text
      @parts.join(' ')
    end
  end
end
