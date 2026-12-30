module Eli
  module Claude
    module Local
      class Offense < Struct.new(:line, :id, :text, keyword_init: true)
        def cite(path)
          "#{path}:#{line} #{id} #{text}"
        end
      end
    end
  end
end
