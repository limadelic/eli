require_relative '../sections'

module Eli
  module Config
    module Layers
      module Limits
        LIMITS = %w[chars max].freeze

        def self.unknown(block)
          pairs(block).reject { |name, limit, _| ok?(name, limit) }
            .map { |name, limit, _| path(name, limit) }
        end

        def self.invalid(block)
          pairs(block).select { |name, limit, value| bad?(name, limit, value) }
            .to_h { |name, limit, value| [path(name, limit), value] }
        end

        def self.bad?(name, limit, value)
          return bodied?(name, limit) if limit.nil?

          known?(name, limit) && !fits?(name, limit, value)
        end

        def self.ok?(name, limit)
          known?(name, limit) || bodied?(name, limit)
        end

        def self.bodied?(name, limit)
          limit.nil? && !Sections.local.bullets(name).nil?
        end

        def self.join(far, near)
          return near unless far.is_a?(Hash) && near.is_a?(Hash)

          far.merge(near) do |_, old, new|
            old.is_a?(Hash) && new.is_a?(Hash) ? old.merge(new) : new
          end
        end

        def self.known(block)
          pairs(block).each_with_object({}) do |(name, limit, value), map|
            next unless known?(name, limit)

            map[name] = map.fetch(name, {}).merge(limit => value)
          end
        end

        def self.pairs(block)
          return [] unless block.is_a?(Hash)

          block.flat_map do |name, body|
            next [[name, nil, body]] unless body.is_a?(Hash)

            body.map { |limit, value| [name, limit, value] }
          end
        end

        def self.known?(name, limit)
          LIMITS.include?(limit) && Sections.local.bullets(name)&.key?(limit)
        end

        def self.fits?(name, limit, value)
          return false unless value.is_a?(Integer)

          value.between?(0, Sections.local.bullets(name)[limit])
        end

        def self.path(name, limit)
          ['local', name, limit].compact.join('.')
        end
      end
    end
  end
end
