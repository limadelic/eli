module Eli
  module Claude
    module Local
      class Finding < Struct.new(:line, :id, :text, keyword_init: true)
        def at(path)
          "#{path}:#{line} #{id} #{text}"
        end
      end
    end
  end
end
