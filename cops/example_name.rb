module RuboCop
  module Cop
    module Eli
      class ExampleName < RuboCop::Cop::Base
        EXAMPLES = %i[it specify example].freeze
        MESSAGE = 'Name has %d words; the limit is %d.'.freeze

        def on_block(node)
          call = node.send_node
          return unless example?(call) && text?(call.first_argument)

          check(call.first_argument)
        end

        private

        def example?(call)
          EXAMPLES.include?(call.method_name) && call.receiver.nil?
        end

        def text?(name)
          name&.str_type? || name&.dstr_type?
        end

        def check(name)
          count = text(name).split.size
          return if count <= cop_config['Max']

          message = format(MESSAGE, count, cop_config['Max'])
          add_offense(name, message: message)
        end

        def text(name)
          return name.value if name.str_type?

          name.children.map { |part| piece(part) }.join
        end

        def piece(part)
          part.str_type? ? part.value : part.source
        end
      end
    end
  end
end
