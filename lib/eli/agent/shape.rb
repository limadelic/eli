module Eli
  module Agent
    def self.shape = Shape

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
