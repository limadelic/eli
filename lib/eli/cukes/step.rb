module Eli
  module Cukes
    Step = Struct.new(:line, :text, :output) do
      def command? = text.start_with?('> ')
    end
  end
end
