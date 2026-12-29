module Eli
  module Claude
    module Project
      class Shape
        def self.keys(_data)
          {
            'file' => :text,
            'size' => :number,
            'bullets' => { 'mark' => :text },
            'links' => 'exist'
          }
        end
      end
    end
  end
end
