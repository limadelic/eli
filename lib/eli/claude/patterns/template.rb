require_relative '../../config/disk'

module Eli
  module Claude
    module Patterns
      class Template
        Disk = Config::Disk
        def initialize(rel)
          @rel = rel
        end

        def regex
          Regexp.new("\\A#{parts.join('(.+)')}\\z")
        end

        def match?(file)
          regex.match?(file)
        end

        def name(file)
          regex.match(file)&.captures&.first
        end

        private

        def parts
          Disk.basename(@rel).split('{name}', -1)
            .map { |part| Regexp.escape(part) }
        end
      end
    end
  end
end
