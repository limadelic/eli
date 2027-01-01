module Eli
  module Cukes
    module Model
      Step = Struct.new(:line, :text, :output) do
        def command? = text.start_with?('> ')
      end
    end
  end
end
