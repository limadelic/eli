module RuboCop
  module Cop
    module Eli
      module Ports
        module Disk
          ROW = {
            consts: {
              'File' => %w[
                join basename dirname extname split
                fnmatch fnmatch? absolute_path? path expand_path absolute_path
              ],
              'FileTest' => [],
              'File::Stat' => [],
              'FileUtils' => [],
              'Tempfile' => [],
              'Dir' => %w[home pwd getwd chdir]
            },
            values: [],
            calls: {
              bare: %w[open],
              'Kernel' => %w[open],
              'IO' => %w[
                read write readlines foreach binread
                binwrite copy_stream sysopen
              ],
              'Pathname' => %w[glob],
              'Find' => %w[find prune],
              'YAML' => %w[load_file safe_load_file unsafe_load_file],
              'Psych' => %w[load_file safe_load_file unsafe_load_file],
              'JSON' => %w[load_file],
              'CSV' => %w[read foreach open table]
            },
            chains: {
              'Pathname' => {
                keep: %w[
                  join + / basename dirname expand_path parent cleanpath
                  relative_path_from sub sub_ext
                ],
                ends: %w[
                  extname split to_s to_path ascend descend
                  absolute? relative?
                ]
              }
            }
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
