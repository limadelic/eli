module RuboCop
  module Cop
    module Eli
      class Port < RuboCop::Cop::Base
        MESSAGE = '%s port: %s outside its adapter.'
        PORTS = {
          'commands' => {
            consts: %w[Open3 PTY],
            values: %w[Kernel Process],
            calls: [
              [[nil, 'self', 'Kernel', 'Process'], %i[system spawn exec]],
              [[nil, 'IO'], %i[popen]],
              [[nil, 'Kernel'], %i[`]]
            ]
          }
        }.freeze

        def on_new_investigation
          @own = nil
        end

        def on_send(node)
          return if own?(node)

          PORTS.each do |port, rules|
            report(port, node, thing(node)) if hits?(rules, node)
          end
        end

        def on_xstr(node)
          PORTS.each do |port, rules|
            report(port, node, 'backticks') if calls?(rules, nil, :`)
          end
        end

        def on_const(node)
          return if receiver?(node) || scope?(node)

          PORTS.each do |port, rules|
            names = rules[:consts] + rules[:values]
            report(port, node, node.source) if names.include?(key_of(node))
          end
        end

        private

        def own?(node)
          node.receiver.nil? && own_names.include?(node.method_name)
        end

        def own_names
          @own ||= processed_source.ast.each_node(:def).map(&:method_name)
        end

        def hits?(rules, node)
          key = key_of(node.receiver)
          rules[:consts].include?(key) || calls?(rules, key, node.method_name)
        end

        def calls?(rules, key, method)
          rules[:calls].any? do |keys, methods|
            keys.include?(key) && methods.include?(method)
          end
        end

        def thing(node)
          return 'backticks' if node.method?(:`)

          rec = node.receiver
          rec ? "#{rec.source}.#{node.method_name}" : node.method_name.to_s
        end

        def receiver?(node)
          node.parent&.send_type? && node.parent.receiver.equal?(node)
        end

        def scope?(node)
          node.parent&.const_type? && node.parent.children.first.equal?(node)
        end

        def key_of(node)
          node&.source&.delete_prefix('::')
        end

        def report(port, node, thing)
          return if adapter?(port)

          add_offense(node, message: format(MESSAGE, port, thing))
        end

        def adapter?(port)
          path = config.path_relative_to_config(processed_source.file_path)
          globs(port).any? do |glob|
            File.fnmatch?(glob, path, File::FNM_PATHNAME)
          end
        end

        def globs(port)
          Array(Hash(cop_config['Adapters'])[port])
        end
      end
    end
  end
end
