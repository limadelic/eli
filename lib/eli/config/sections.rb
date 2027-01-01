require_relative '../claude/local/files/texts'
require_relative 'disk'

module Eli
  module Config
    class Sections
      Texts = Claude::Local::Files::Texts

      def self.local
        new(Texts.new.template, 'sections')
      end

      def initialize(template, key)
        @template = template
        @key = key
      end

      def names
        @template.value(@key).to_h.keys
      end

      def bullets(name)
        own = @template.value(@key, name, 'bullets')
        return unless own

        @template.limit(name, 'bullets', @template.value('bullets') || own)
      end

      def open?
        @template.open?
      end
    end
  end
end
