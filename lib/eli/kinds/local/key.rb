module Eli
  module Kinds
    module Local
      module Key
        DATED = Checks::Nodate::DATED
        Text = Eli::Claude::Md::Blocks::Text
        S = Text::SPACES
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
