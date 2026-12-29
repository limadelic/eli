require_relative '../../schema/template'

module Eli
  module Kinds
    class Pr
      class Rules
        Template = Schema::Template

        def self.keys(_data)
          size = { 'files' => :number, 'lines' => :number }
          { 'branches' => :list, 'done' => { 'min' => size, 'max' => size } }
        end

        def initialize(template = Template.new('pr', Rules))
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
end
