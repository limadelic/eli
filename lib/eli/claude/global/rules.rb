require_relative '../md/limits/lines'
require_relative 'regions'
require_relative '../md/limits/links'

module Eli
  module Claude
    module Global
      module Rules
        include Md::Limits
        PER_REGION = Regions::CHECKS
        CHECKS = {
          'lines' => Lines, **PER_REGION,
          'regions' => Regions, 'links' => Links
        }.freeze

        def self.check(id) = CHECKS.fetch(id)
        def self.per_region = Regions.per_region

        def self.keys(data)
          shapes = CHECKS.to_h { |name, kind| [name, kind.keys(data[name])] }
          shapes.merge('file' => :text)
        end
      end
    end
  end
end
