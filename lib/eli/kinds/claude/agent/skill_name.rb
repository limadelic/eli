require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class SkillName
          Finding = Output::Finding

          OUTSIDE = /[^a-z0-9-]/
          WORDS = 'has a character other than a-z, 0-9 and dash'.freeze

          def initialize(doc, file)
            @doc = doc
            @folder = File.basename(File.dirname(File.expand_path(file)))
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
            found << "#{name} is not its folder #{@folder}" if name != @folder
            found << "#{name} #{WORDS}" if name.match?(OUTSIDE)
            found
          end
        end
      end
    end
  end
end
