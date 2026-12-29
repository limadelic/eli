require 'digest'

module RuboCop
  module Cop
    module Eli
      module FolderFiles
        def on_new_investigation
          return if bad.empty?

          add_offense(processed_source.buffer.source_range, message: message)
        end

        def external_dependency_checksum
          Digest::SHA1.hexdigest(entries.join("\n"))
        end

        private

        def bad
          @bad ||= counted.reject { |_, count| fine?(count) }
        end

        def message
          bad.map { |folder, count| line(folder, count) }.join("\n")
        end

        def counted
          folders.map { |folder| [folder, files(folder)] }
        end

        def folders
          (roots + populated).reject { |folder| skipped?(folder) }
        end

        def skipped?(folder)
          skip.any? { |pattern| File.fnmatch(pattern, folder) }
        end

        def files(folder)
          entries.count do |path|
            File.dirname(path) == folder && !subfolders.include?(path)
          end
        end

        def subs(folder)
          populated.count { |path| File.dirname(path) == folder }
        end

        def populated
          @populated ||= subfolders.select do |dir|
            leaves.any? { |path| path.start_with?("#{dir}/") }
          end
        end

        def leaves
          @leaves ||= entries - subfolders
        end

        def subfolders
          @subfolders ||= roots.flat_map do |root|
            Dir.glob('**/*/', base: full(root)).map do |path|
              File.join(root, path.delete_suffix('/'))
            end
          end
        end

        def entries
          @entries ||= roots.flat_map do |root|
            Dir.glob('**/*', base: full(root)).map do |path|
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

        def skip
          Array(cop_config['Skip'])
        end

        def fine?(count)
          count <= max
        end

        def max
          cop_config['Max']
        end

        def noun(count, word = 'file')
          count == 1 ? word : "#{word}s"
        end
      end
    end
  end
end
