module Eli
  module Config
    class Word
      KINDS = %w[agent claude local skill].freeze
      WORDS = %w[global help local pr rules skill].freeze
      HINT = 'use agent, claude, local or skill'.freeze

      def initialize(name, entry)
        @name = name
        @entry = entry
      end

      def faults
        return ["patterns: #{@name} is a command word"] if command?
        return ["patterns: #{@name} is not a map"] unless @entry.is_a?(Hash)

        @entry.filter_map { |kind, path| fault(kind, path) }
      end

      private

      def command?
        WORDS.include?(@name)
      end

      def fault(kind, path)
        return unknown(kind) unless KINDS.include?(kind)
        return bad_path(kind) unless path.is_a?(String) && !path.strip.empty?
        return local if kind == 'local' && path.scan('{name}').size != 1

        nil
      end

      def unknown(kind)
        %(patterns: #{@name} unknown kind "#{kind}", #{HINT})
      end

      def bad_path(kind)
        "patterns: #{@name}.#{kind} is not a path"
      end

      def local
        "patterns: #{@name}.local must have {name} one time"
      end
    end
  end
end
