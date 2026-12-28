module RuboCop
  module Cop
    module Eli
      module Door
        private

        def const?(node)
          node.const_type? || free?(node)
        end

        def free?(node)
          return false unless node.send_type? && node.receiver&.const_type?

          node.arguments.empty? && door?(node.receiver, node.method_name)
        end

        def door?(const, method)
          name = door(const, method)
          file = "#{path_of(name)}.rb"
          line = "def self.#{method} = #{name.split('::').last}"
          File.file?(file) &&
            File.foreach(file).any? { |text| text.strip == line }
        end

        def door(const, method)
          return unless method

          "#{name_of(const)}::#{method.to_s.split('_').map(&:capitalize).join}"
        end

        def path_of(full)
          File.join(base, 'lib', *full.split('::').map { |part| snake(part) })
        end

        def snake(part)
          part.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
        end
      end
    end
  end
end
