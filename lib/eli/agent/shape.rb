module Eli
  module Agent
    class Shape
      def self.keys(_data)
        { 'frontmatter' => { 'name' => :number, 'description' => :number } }
      end
    end
  end
end
