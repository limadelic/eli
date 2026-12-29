require 'pathname'
require_relative '../../../ports/disk'
require_relative '../../../ports/yaml'
require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Refs
          Finding = Output::Finding
          Disk = Ports::Disk
          Yaml = Ports::Yaml
          AGENT = %r{(\A|/)\.claude/agents/[^/]+\z}

          def initialize(doc, file, home)
            @doc = doc
            @file = File.expand_path(file)
            @home = home
          end

          def findings
            return [] unless @file.match?(AGENT)
            return [] if @doc.broken? || @doc.tagged?

            missing.map do |name, line|
              Finding.new(line, nil, "skills #{name} does not exist")
            end
          end

          private

          def missing
            names.select { |name, _| plain?(name) && !found?(name) }
          end

          def names
            value, node = @doc.field('skills')
            return scalar_names(value, node) if Yaml.scalar?(node)

            list_names(value, node)
          end

          def scalar_names(value, node)
            return [] unless value.is_a?(String)

            value.split(',').map { |part| [part.strip, node.start_line + 2] }
          end

          def list_names(value, node)
            return [] unless Yaml.list?(node)

            node.children.zip(value).filter_map do |child, item|
              [item, child.start_line + 2] if item.is_a?(String)
            end
          end

          def plain?(name)
            !name.empty? && !name.include?(':')
          end

          def found?(name)
            paths(name).any? { |path| Disk.file?(path) }
          end

          def paths(name)
            (Pathname.new(project).ascend.map(&:to_s) << @home).map do |dir|
              Disk.join(dir, '.claude', 'skills', name, 'SKILL.md')
            end
          end

          def project
            File.dirname(File.dirname(File.dirname(@file)))
          end
        end
      end
    end
  end
end
