require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
      module Agent
        class Field
          Fault = Schema::Fault

          def initialize(doc, id, max)
            @doc = doc
            @id = id
            @max = max
          end

          def faults
            return [wrong] if @doc.nested?(@id)
            return [missing] if value.empty?
            return [long] if value.size > @max

            []
          end

          private

          def value
            @doc.value(@id)
          end

          def wrong
            Fault.new(@doc.line(@id), nil, "#{@id} is not a string")
          end

          def missing
            Fault.new(1, nil, "#{@id} missing")
          end

          def long
            Fault.new(@doc.line(@id), nil, "#{@id} #{value.size} > #{@max}")
          end
        end
      end
    end
  end
end
