module Eli
  module Kinds
    module Local
      class Hit < Struct.new(:line, :id, :text, keyword_init: true)
      end
    end
  end
end
