require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Naming
          Finding = Output::Finding

          def initialize(doc)
            @doc = doc
          end

          def findings
            return [] if name.empty?

            notes.map do |note|
              Finding.new(@doc.line('name'), nil, "name #{note}")
            end
          end

          private

          def name
            @doc.value('name')
          end

          def notes
            found = []
            found << "#{name} has a colon" if name.include?(':')
            found << "#{name} starts with a dash" if name.start_with?('-')
            found
          end
        end
      end
    end
  end
end
