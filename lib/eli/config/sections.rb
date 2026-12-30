require_relative '../claude/global/lint'
require_relative '../claude/local/texts'
require_relative 'disk'
require_relative 'template'
require_relative 'values'

module Eli
  module Config
    class Sections
      Rules = Claude::Global::Rules
      Texts = Claude::Local::Texts
      GLOBAL = Claude::Global::Lint::PATH
      LOCAL = Texts::PATH

      def self.global
        home = Disk.home
        config = Values.new(Disk.dirname(file(home)), home, Disk.cwd)
        section = config.section('global')
        new(Template.new(GLOBAL, Rules, section, config.label), 'regions')
      end

      def self.local
        new(Template.new(LOCAL, Texts), 'sections')
      end

      def self.file(home)
        Template.new(GLOBAL, Rules).file.sub(/\A~/, home)
      end

      def initialize(template, key)
        @template = template
        @key = key
      end

      def names
        @template.value(@key).to_h.keys
      end

      def open?
        @template.open?
      end
    end
  end
end
