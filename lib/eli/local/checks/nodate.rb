module Eli
  module Local
    module Checks
      class Nodate < Check
        ID = 'local/nodate'.freeze
        RULE = '- A ruling has no date.'
        MONTHS = %w[
          jan(?:uary)? feb(?:ruary)? mar(?:ch)? apr(?:il)? may jun(?:e)?
          jul(?:y)? aug(?:ust)? sep(?:t(?:ember)?)? oct(?:ober)?
          nov(?:ember)? dec(?:ember)?
        ].join('|')
        ISO = '\d{4}-\d{2}-\d{2}'.freeze
        DAY = '\d{1,2}(?:st|nd|rd|th)?'.freeze
        MONTHDAY = "#{BEFORE}(?:#{MONTHS})\\.? #{DAY}#{AFTER}"
        DAYMONTH = "#{BEFORE}#{DAY} (?:#{MONTHS})#{AFTER}"
        DATED = /\A- .*(?:#{ISO}|#{MONTHDAY}|#{DAYMONTH})/

        def flag?(row)
          DATED.match?(folded(row))
        end

        def message(_row)
          'has a date, cut it'
        end
      end
    end
  end
end
