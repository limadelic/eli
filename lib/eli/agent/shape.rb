module Eli
  module Agent
    class Shape
      def self.keys(_data)
        {
          'frontmatter' => { 'name' => :number, 'description' => :number },
          'sections' => :number,
          'steps' => :number,
          'step' => :number,
          'bullet' => :text
        }
      end
    end
  end
end
