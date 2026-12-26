module RuboCop
  module Cop
    module Eli
      class SpecLength < RuboCop::Cop::Base
        MESSAGE = 'Spec has %d lines; the limit is %d.'.freeze

        def on_new_investigation
          count = processed_source.raw_source.lines.size
          return if count <= cop_config['Max']

          message = format(MESSAGE, count, cop_config['Max'])
          add_offense(processed_source.buffer.line_range(1), message: message)
        end
      end
    end
  end
end
