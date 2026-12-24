module Eli
  module Local
    class Hit < Struct.new(:line, :id, :text, keyword_init: true)
    end
  end
end
