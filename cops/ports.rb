module RuboCop
  module Cop
    module Eli
      module Ports
        TAKEN = %w[Kernel Process].freeze

        TABLE = {
          'commands' => {
            consts: { 'Open3' => [], 'PTY' => [] },
            values: %w[Kernel Process],
            calls: {
              'bare' => %w[system spawn exec popen `],
              'self' => %w[system spawn exec],
              'Kernel' => %w[system spawn exec `],
              'Process' => %w[system spawn exec],
              'IO' => %w[popen]
            },
            chains: {}
          },
          'disk' => {
            consts: {
              'File' => %w[
                join basename dirname extname split
                fnmatch fnmatch? absolute_path? path expand_path absolute_path
              ],
              'FileTest' => [],
              'File::Stat' => [],
              'FileUtils' => [],
              'Tempfile' => [],
              'Find' => [],
              'Dir' => %w[home pwd getwd]
            },
            values: [],
            calls: {
              'bare' => %w[open],
              'Kernel' => %w[open],
              'IO' => %w[
                read write readlines foreach binread
                binwrite copy_stream sysopen
              ],
              'Pathname' => %w[pwd glob getwd],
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
          },
          'terminal' => {
            consts: {
              'ARGF' => [], 'ARGV' => [], 'Readline' => [], 'Reline' => [],
              '$stdout' => [], '$stderr' => [], '$stdin' => [],
              'STDOUT' => [], 'STDERR' => [], 'STDIN' => []
            },
            values: [],
            calls: {
              'bare' => %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'self' => %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'Kernel' => %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'IO' => %w[console]
            },
            chains: {}
          },
          'clock' => {
            consts: {},
            values: %w[Time Date DateTime],
            calls: {
              'bare' => %w[sleep],
              'self' => %w[sleep],
              'Kernel' => %w[sleep],
              'Process' => %w[clock_gettime],
              'Time' => %w[now],
              'Date' => %w[today],
              'DateTime' => %w[now],
              'Timeout' => %w[timeout]
            },
            empty: { 'Time' => %w[new] },
            chains: {}
          }
        }.freeze
      end
    end
  end
end
