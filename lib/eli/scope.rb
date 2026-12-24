module Eli
  class Scope
    attr_reader :regions

    def initialize(region)
      @regions = [region]
    end
  end
end
