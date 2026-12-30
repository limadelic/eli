require_relative '../config/template'

module Eli
  module Pr
    class Rules
      Template = Config::Template
      PATH = File.expand_path('pr.yml', __dir__)

      def self.keys(_data)
        size = { 'files' => :number, 'lines' => :number }
        {
          'branches' => :list,
          'move' => :number,
          'done' => { 'min' => size, 'max' => size }
        }
      end

      def initialize(template = Template.new(PATH, Rules))
        @template = template
      end

      def branches
        @template.value('branches')
      end

      def move
        @template.value('move')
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
