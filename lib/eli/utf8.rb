module Eli
  module Utf8
    def self.of(text)
      text.dup.force_encoding(Encoding::UTF_8).scrub
    end

    def self.read(path)
      of(File.binread(path))
    end
  end
end
