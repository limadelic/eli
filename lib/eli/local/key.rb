module Eli
  module Local
    module Key
      S = Reader::Text::SPACES
      PATTERN = /\A- ([^#{S}:"][^#{S}:]*(?: [^#{S}:]+)*): [^#{S}]/

      def self.of(text)
        PATTERN.match(text)&.[](1)
      end
    end
  end
end
