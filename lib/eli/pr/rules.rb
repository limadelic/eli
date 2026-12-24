module Eli
  class Pr
    class Rules
      def initialize(template = Template.new('pr'))
        @template = template
      end

      def branches
        @template.value('branches')
      end

      def max
        @template.value('done', 'max')
      end

      def min
        @template.value('done', 'min')
      end
    end
  end
end
