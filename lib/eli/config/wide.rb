require_relative '../output/error'

module Eli
  module Config
    include Output
    class Wide < Error
    end
  end
end
