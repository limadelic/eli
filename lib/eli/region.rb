module Eli
  class Region
    attr_reader :name, :bullets

    def initialize(name)
      @name = name
      @bullets = []
    end
  end
end
