module RuboCop
  module Cop
    module Eli
      class UnitSpec < RuboCop::Cop::Base
        MESSAGE = 'A spec is a unit test; %s needs a cuke.'.freeze
        CONSTS = %i[FileUtils Tempfile Open3 Pathname PTY].freeze
        MOCKS = %i[stub stub! mock mock! dont_allow].freeze
        DISK = %w[File Dir IO].freeze
        TEXT = %i[
          join basename dirname extname split fnmatch fnmatch? expand_path
        ].freeze
        LIBS = %w[tmpdir tempfile fileutils open3 pathname pty].freeze
        RUN = %i[system spawn exec].freeze
        LOADS = %i[load_file safe_load_file unsafe_load_file].freeze
        OWNERS = [nil, 'Kernel', 'Process'].freeze

        def on_const(node)
          return unless CONSTS.include?(node.short_name)
          return if mocked?(node)

          report(node)
        end

        def on_send(node)
          return unless disk?(node) || run?(node) || lib?(node) || load?(node)

          report(node)
        end

        def on_xstr(node)
          report(node)
        end

        private

        def report(node)
          add_offense(node, message: format(MESSAGE, node.source))
        end

        def mocked?(node)
          call = node.parent
          call&.send_type? && call.receiver.nil? &&
            MOCKS.include?(call.method_name) && call.first_argument.equal?(node)
        end

        def disk?(node)
          return false if TEXT.include?(node.method_name)

          DISK.include?(owner(node))
        end

        def run?(node)
          RUN.include?(node.method_name) && OWNERS.include?(owner(node))
        end

        def load?(node)
          LOADS.include?(node.method_name)
        end

        def owner(node)
          rec = node.receiver
          return unless rec
          return rec.const_name if rec.const_type?

          rec.source
        end

        def lib?(node)
          arg = node.first_argument
          return false unless node.method_name == :require && arg&.str_type?

          LIBS.include?(arg.value)
        end
      end
    end
  end
end
