module Eli
  class Document
    attr_reader :label

    def initialize(text, label)
      @rows = text.gsub("\r\n", "\n").tr("\r", "\n").lines
      @label = label
    end

    def size
      @rows.size
    end
  end
end
