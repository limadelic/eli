module Eli
  module Config
    module Scanner
      TEXT = /\A(?:yes|no|on|off|\d{4}-\d{1,2}-\d{1,2}.*)\z/i

      def tokenize(value)
        TEXT.match?(value) ? value : super
      end
    end
  end
end
