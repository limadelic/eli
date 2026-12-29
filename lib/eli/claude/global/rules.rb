require_relative '../md/limits/lines'
require_relative '../md/limits/bullets'
require_relative 'regions'
require_relative '../md/limits/links'

module Eli
  module Claude
    module Global
      module Rules
        include Md::Limits
        CHECKS = {
          'lines' => Lines, 'bullets' => Bullets,
          'regions' => Regions, 'links' => Links
        }.freeze

        def self.check(id) = CHECKS.fetch(id)

        def self.keys(data)
          shapes = CHECKS.to_h { |name, kind| [name, kind.keys(data[name])] }
          shapes.merge('file' => :text)
        end

        def self.per_region
          singles = CHECKS.reject { |_, kind| kind.whole? }
          singles.transform_values { |kind| kind.keys(nil) }
        end
      end
    end
  end
end
