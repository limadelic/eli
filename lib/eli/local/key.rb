module Eli
  module Local
    module Key
      S = Reader::Text::SPACES
      PATTERN = /\A- ([^#{S}:"][^#{S}:]*(?: [^#{S}:]+)*): [^#{S}]/

      def self.of(text)
        PATTERN.match(text)&.[](1)
      end

      def self.dated?(text)
        key = of(text)
        !key.nil? && Checks::Nodate::DATED.match?(key.downcase(:ascii))
      end

      def self.body(text)
        dated?(text) ? text.split(':', 2).last : text
      end
    end
  end
end
