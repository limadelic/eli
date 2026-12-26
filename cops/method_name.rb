module RuboCop
  module Cop
    module Eli
      class MethodName < RuboCop::Cop::Base
        WORDS = 'Method %s has %d words; the limit is 2.'.freeze
        LONG = 'Method %s is %d characters; two words get 12.'.freeze
        ACCESSORS = %i[attr_reader attr_writer attr_accessor].freeze
        NAMERS = %i[define_method let let! subject].freeze

        def on_def(node)
          check(node, node.method_name)
        end
        alias on_defs on_def

        def on_send(node)
          named_args(node).each { |arg| check(arg, arg.value) }
        end

        private

        def check(node, name)
          return if allowed?(name)

          text = bare(name)
          return too_many(node, text) if words_in(text) > 2

          too_long(node, text) if words_in(text) == 2 && text.length > 12
        end

        def allowed?(name)
          Array(cop_config['Allowed']).include?(name.to_s)
        end

        def bare(name)
          name.to_s.sub(/\A_/, '').sub(/[?!=]\z/, '')
        end

        def words_in(text)
          text.split('_').size
        end

        def too_many(node, text)
          message = format(WORDS, text, words_in(text))
          add_offense(node, message: message, severity: :error)
        end

        def too_long(node, text)
          message = format(LONG, text, text.length)
          add_offense(node, message: message, severity: :warning)
        end

        def named_args(node)
          case node.method_name
          when *ACCESSORS then node.arguments.select(&:sym_type?)
          when *NAMERS then literal(node.first_argument)
          else []
          end
        end

        def literal(arg)
          arg && (arg.sym_type? || arg.str_type?) ? [arg] : []
        end
      end
    end
  end
end
