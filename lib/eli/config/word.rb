module Eli
  module Config
    class Word
      FILES = %w[agent claude local skill].freeze
      WORDS = %w[cukes dsl global help langs local pr rules skill].freeze
      HINT = 'use agent, claude, local or skill'.freeze

      def initialize(name, entry)
        @name = name
        @entry = entry
      end

      def faults
        return ["patterns: #{@name} is a command word"] if command?
        return ["patterns: #{@name} is not a map"] unless @entry.is_a?(Hash)

        @entry.filter_map { |file, path| fault(file, path) }
      end

      private

      def command?
        WORDS.include?(@name)
      end

      def fault(file, path)
        return unknown(file) unless FILES.include?(file)
        return bad_path(file) unless path.is_a?(String) && !path.strip.empty?
        return local if file == 'local' && path.scan('{name}').size != 1

        nil
      end

      def unknown(file)
        %(patterns: #{@name} unknown file "#{file}", #{HINT})
      end

      def bad_path(file)
        "patterns: #{@name}.#{file} is not a path"
      end

      def local
        "patterns: #{@name}.local must have {name} one time"
      end
    end
  end
end
