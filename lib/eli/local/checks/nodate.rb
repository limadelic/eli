module Eli
  module Local
    module Checks
      def self.dated?(...) = Nodate.dated?(...)

      class Nodate < Check
        ID = 'local/nodate'.freeze
        RULE = '- A ruling has no date.'

        def self.rule(_rules = nil) = RULE

        def id = ID
        MONTHS = %w[
          jan(?:uary)? feb(?:ruary)? mar(?:ch)? apr(?:il)? may jun(?:e)?
          jul(?:y)? aug(?:ust)? sep(?:t(?:ember)?)? oct(?:ober)?
          nov(?:ember)? dec(?:ember)?
        ].join('|')
        ISO = '\d{4}-\d{2}-\d{2}'.freeze
        DAY = '\d{1,2}(?:st|nd|rd|th)?'.freeze
        MONTHDAY = "#{BEFORE}(?:#{MONTHS})\\.? #{DAY}#{AFTER}"
        DAYMONTH = "#{BEFORE}#{DAY} (?:#{MONTHS})#{AFTER}"
        DATED = /#{ISO}|#{MONTHDAY}|#{DAYMONTH}/

        def self.dated?(text) = DATED.match?(text.downcase(:ascii))
        KEYED = 'key has a date, use "- <key>: <words>"'.freeze

        def hits(rows)
          rulings(rows).flat_map do |row|
            lines(row).map { |text| hit(row, text) }
          end
        end

        def message(_row)
          'has a date, cut it'
        end

        private

        def lines(row)
          found = []
          found << KEYED if Key.dated?(folded(row))
          found << message(row) if DATED.match?(Key.body(folded(row)))
          found
        end
      end
    end
  end
end
