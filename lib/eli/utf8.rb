module Eli
  module Utf8
    CONTROL = /[\x00-\x08\x0b-\x1f\x7f]/

    def self.of(text)
      text.dup.force_encoding(Encoding::UTF_8).scrub
    end

    def self.show(text)
      text.gsub(CONTROL) do |char|
        char == "\0" ? '\0' : format('\x%02x', char.ord)
      end
    end

    def self.read(path)
      of(File.binread(path))
    end
  end
end
