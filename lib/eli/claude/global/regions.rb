require_relative '../../output/finding'
require_relative '../md/limits/bullets'

module Eli
  module Claude
    module Global
      class Regions
        Bullets = Md::Limits::Bullets
        Finding = Output::Finding
        CHECKS = { 'bullets' => Bullets }.freeze

        def self.whole?
          true
        end

        def self.keys(value)
          rule = { 'required' => :bool }.merge(per_region)
          return {} unless value.is_a?(Hash)

          value.to_h { |name, _| [name, rule] }
        end

        def self.per_region
          CHECKS.transform_values { |kind| kind.keys(nil) }
        end

        def initialize(document, rules)
          @document = document
          @rules = rules
        end

        def findings
          strays + missing
        end

        private

        def strays
          named.reject { |region| known?(region.name) }.map do |region|
            Finding.new(region.line, nil, "#{region.name} is not a region")
          end
        end

        def missing
          @rules.select { |_, rule| rule && rule['required'] }
            .select { |name, _| absent?(name) }
            .map { |name, _| Finding.new(1, nil, "#{name} is missing") }
        end

        def named
          @document.regions.reject { |region| region.name.nil? }
        end

        def known?(name)
          @rules.keys.any? { |key| key.casecmp?(name) }
        end

        def absent?(name)
          named.none? { |region| region.name.casecmp?(name) }
        end
      end
    end
  end
end
