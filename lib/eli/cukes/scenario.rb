module Eli
  module Cukes
    Scenario = Struct.new(:line, :name, :steps, :examples, :background)
  end
end
