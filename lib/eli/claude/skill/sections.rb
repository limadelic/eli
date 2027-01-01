require_relative '../../output/finding'

module Eli
  module Claude
    module Skill
      class Sections
        Finding = Output::Finding

        def initialize(body, max)
          @body = body
          @max = max
        end

        def findings
          heads = @body.headings
          return [] unless heads.size > @max

          over = heads.size - @max
          text = "sections #{heads.size} > #{@max}, cut or merge #{over}"
          [Finding.new(heads[@max].line, nil, text)]
        end
      end
    end
  end
end
