require_relative 'checks/lines'
require_relative 'checks/bullets'
require_relative 'checks/regions'
require_relative 'checks/links'

module Eli
  module Schema
    module Checks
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
