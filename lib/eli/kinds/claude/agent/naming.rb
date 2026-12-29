require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
      module Agent
        class Naming
          Fault = Schema::Fault

          def initialize(doc)
            @doc = doc
          end

          def faults
            return [] if name.empty?

            notes.map do |note|
              Fault.new(@doc.line('name'), nil, "name #{note}")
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
