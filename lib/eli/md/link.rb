module Eli
  module Md
    def self.link(...) = Link.new(...)

    Link = Struct.new(:line, :region, :target)
  end
end
