module Eli
  module Claude
    module Md
      class Region
        HEADING = /\A#+\s+(.*?)(\s+#+)?\s*\z/
        attr_reader :name, :line, :bullets

        def initialize(name, line = nil)
          @name = name
          @line = line
          @bullets = []
        end
      end
    end
  end
end
