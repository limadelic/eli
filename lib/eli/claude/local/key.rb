require_relative '../md/text'
module Eli
  module Claude
    module Local
      module Key
        Text = Md::Text
        S = Text::SPACES
        MONTHS = %w[
          jan(?:uary)? feb(?:ruary)? mar(?:ch)? apr(?:il)? may jun(?:e)?
          jul(?:y)? aug(?:ust)? sep(?:t(?:ember)?)? oct(?:ober)?
          nov(?:ember)? dec(?:ember)?
        ].join('|')
        ISO = '\d{4}-\d{2}-\d{2}'.freeze
        DAY = '\d{1,2}(?:st|nd|rd|th)?'.freeze
        BEFORE = '(?<![a-z0-9_])'.freeze
        AFTER = '(?![a-z0-9_])'.freeze
        MONTHDAY = "#{BEFORE}(?:#{MONTHS})\\.? #{DAY}#{AFTER}"
        DAYMONTH = "#{BEFORE}#{DAY} (?:#{MONTHS})#{AFTER}"
        NUMBERED = '(?<![\w/.])' \
                   '(?:\d{1,2}/\d{1,2}/\d{4}|\d{2}\.\d{2}\.\d{4})' \
                   '(?![\w/])'.freeze
        DATED = /#{ISO}|#{NUMBERED}|#{MONTHDAY}|#{DAYMONTH}/
        PATTERN = /\A- ([^#{S}:"][^#{S}:]*(?: [^#{S}:]+)*): [^#{S}]/
        TIMED = /\A- ([^#{S}:]+(?:(?: |:(?=[^#{S}]))[^#{S}:]+)*): [^#{S}]/

        def self.of(text)
          PATTERN.match(text)&.[](1) || timed(text)
        end

        def self.timed(text)
          key = TIMED.match(text)&.[](1)
          key if key && DATED.match?(key.downcase(:ascii))
        end

        def self.dated?(text)
          key = of(text)
          !key.nil? && DATED.match?(key.downcase(:ascii))
        end

        def self.body(text)
          dated?(text) ? text.split(': ', 2).last : text
        end
      end
    end
  end
end
