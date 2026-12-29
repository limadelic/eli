require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Field
          Finding = Output::Finding

          def initialize(doc, id, max)
            @doc = doc
            @id = id
            @max = max
          end

          def findings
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
            Finding.new(@doc.line(@id), nil, "#{@id} is not a string")
          end

          def missing
            Finding.new(1, nil, "#{@id} missing")
          end

          def long
            Finding.new(@doc.line(@id), nil, "#{@id} #{value.size} > #{@max}")
          end
        end
      end
    end
  end
end
