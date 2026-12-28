require 'psych'

module Eli
  module Settings
    def self.scanner(...) = Scanner.new(...)

    class Scanner < Psych::ScalarScanner
      TEXT = /\A(?:yes|no|on|off|\d{4}-\d{1,2}-\d{1,2}.*)\z/i

      def tokenize(value)
        TEXT.match?(value) ? value : super
      end
    end
  end
end
