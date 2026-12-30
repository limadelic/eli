require_relative '../output/error'

module Eli
  module Config
    include Output
    class Broken < Error
    end
  end
end
