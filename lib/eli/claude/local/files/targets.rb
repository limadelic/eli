require_relative '../../../config/disk'
require_relative '../../md/walk'

module Eli
  module Claude
    module Local
      module Files
        class Targets
          include Config
          Walk = Md::Walk
          LOCAL = Walk::LOCAL
          MODES = %w[role gig].freeze

          def initialize(argv, dir)
            @argv = argv
            @dir = dir
          end

          def names
            @names ||= bare? ? [Disk.expand(file_name, @dir)] : paths
          end

          def good
            targets.select { |path| Walk.open?(path) }
          end

          def unread
            targets.reject { |path| Walk.open?(path) }
          end

          def missing
            @missing ||= names.reject { |name| present?(name) }
          end

          def shown(name)
            return name if bare? || !Disk.directory?(name)

            "#{name.sub(%r{/+\z}, '')}/#{file_name}"
          end

          def bare?
            fork? || paths.empty?
          end

          def mode
            MODES.include?(@argv[0]) ? @argv[0] : nil
          end

          private

          def targets
            @targets ||=
              names.select { |name| exists?(name) }
                .flat_map { |name| walked(name) }
          end

          def walked(name)
            @walked ||= {}
            @walked[name] ||= Walk.new.targets([name]).select do |path|
              path == name || Disk.directory?(path) || path.match?(LOCAL)
            end
          end

          def present?(name)
            return walked(name).any? if !bare? && Disk.directory?(name)

            exists?(name)
          end

          def exists?(name)
            Disk.exist?(name) && !(bare? && Disk.directory?(name))
          end

          def fork?
            @argv[0] == 'fork'
          end

          def file_name
            parts = ['CLAUDE.local', fork? ? @argv[1] : nil, 'md']
            parts.compact.reject(&:empty?).join('.')
          end

          def paths
            mode ? @argv.drop(1) : @argv
          end
        end
      end
    end
  end
end
