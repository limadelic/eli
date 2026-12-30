require 'digest'

module RuboCop
  module Cop
    module Eli
      class FilePrefix < RuboCop::Cop::Base
        def on_new_investigation
          return if faults.empty?

          add_offense(
            processed_source.buffer.source_range,
            message: faults.join("\n")
          )
        end

        def external_dependency_checksum
          Digest::SHA1.hexdigest(entries.join("\n"))
        end

        private

        def faults
          folders = entries.group_by { |path| File.dirname(path) }
          folders.flat_map { |folder, paths| fault_lines(folder, paths) }
        end

        def fault_lines(folder, paths)
          prefixes(paths).select { |_, count| count > max }.map do |word, count|
            "#{folder}/#{word}_*: #{count} files, make a folder #{word}"
          end
        end

        def prefixes(paths)
          paths.filter_map { |path| prefix(path) }.tally
        end

        def prefix(path)
          name = File.basename(path, '.rb').delete_suffix('_spec')
          name.split('_').first if name.include?('_')
        end

        def entries
          @entries ||= roots.flat_map do |root|
            Dir.glob('**/*.rb', base: full(root)).map do |path|
              File.join(root, path)
            end
          end
        end

        def full(path)
          File.join(base, path)
        end

        def base
          File.dirname(config.loaded_path)
        end

        def roots
          Array(cop_config['Roots'])
        end

        def max
          cop_config['Max']
        end
      end
    end
  end
end
