module Eli
  module Cukes
    module Model
      Scenario = Struct.new(
        :line, :name, :steps, :examples, :background, :tables
      )
    end
  end
end
