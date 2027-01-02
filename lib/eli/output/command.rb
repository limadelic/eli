require 'open3'

module Eli
  module Output
    module Command
      Missing = Struct.new(:program) do
        def success? = false
      end

      def self.run(words, env = {})
        Open3.capture3(env, *words)
      rescue Errno::ENOENT
        ['', "#{words.first}: not found", Missing.new(words.first)]
      end
    end
  end
end
