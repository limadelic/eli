require 'cgi/escape'
require 'strscan'

module Eli
  module Local
    class Inline
      ESCAPE = /\\([!-\/:-@\x5b-\x60{-~])/
      BREAK = /\\\n/
      TICKS = /`+/
      HTML = %r{<!--.*?-->|</?[A-Za-z][A-Za-z0-9-]*(?:\s[^<>]*)?/?>}m
      AUTO = %r{<([A-Za-z][A-Za-z0-9+.-]{1,31}:[^<>\s]*|[^<>\s@]+@[^<>\s]+)>}
      IMAGE = %r{!\[[^\]]*\]\([^)]*\)}
      LINK = %r{\[((?:[^\[\]]|\[[^\[\]]*\])*)\]\([^()]*\)}
      DELIM = /\*+|_+/
      NUMBER = '#[0-9]{1,7}|#[xX][0-9a-fA-F]{1,6}'
      ENTITY = /&(?:#{NUMBER}|[A-Za-z][A-Za-z0-9]{1,31});/
      RULES = %i[
        escaped entity hard ticks autolink html image link emphasis
      ].freeze

      def self.plain(text)
        new(text).tokens.map { |kind, value| spell(kind, value) }.join
      end

      def self.words(text)
        new(text).tokens.map { |kind, value| top(kind, value) }.join
      end

      def self.spell(kind, value = nil)
        return value.map { |part| spell(*part) }.join if kind == :wrap

        { break: ' ', image: '' }.fetch(kind, value)
      end

      def self.top(kind, value)
        %i[wrap image].include?(kind) ? '' : spell(kind, value)
      end

      def initialize(text)
        @text = text
        @scan = StringScanner.new(text, fixed_anchor: true)
        @closer = Closer.new(text, @scan)
      end

      def tokens
        out = []
        out << token until @scan.eos?
        out
      end

      private

      def token
        found = RULES.lazy.filter_map { |rule| send(rule) }.first
        found || [:text, @scan.getch]
      end

      def escaped
        [:text, @scan[1]] if @scan.scan(ESCAPE)
      end

      def entity
        [:text, CGI.unescapeHTML(@scan.matched)] if @scan.scan(ENTITY)
      end

      def hard
        [:break] if @scan.scan(BREAK)
      end

      def ticks
        run = @scan.scan(TICKS)
        return unless run

        body = @scan.scan_until(closer(run.size))
        body ? [:code, body[0...-run.size]] : [:text, run]
      end

      def closer(size)
        Regexp.new("(?<!`)#{'`' * size}(?!`)")
      end

      def autolink
        [:wrap, [[:text, @scan[1]]]] if @scan.scan(AUTO)
      end

      def html
        [:html, @scan.matched] if @scan.scan(HTML)
      end

      def image
        [:image] if @scan.scan(IMAGE)
      end

      def link
        [:wrap, Inline.new(@scan[1]).tokens] if @scan.scan(LINK)
      end

      def emphasis
        mark = @scan.scan(DELIM)
        return unless mark

        body = opens?(mark) && @closer.find(mark)
        body ? [:wrap, Inline.new(body).tokens] : [:text, mark]
      end

      def opens?(mark)
        start = @scan.charpos - mark.size
        Flank.new(mark, before(start), @text[@scan.charpos] || ' ').opener?
      end

      def before(at)
        at.zero? ? ' ' : @text[at - 1]
      end
    end
  end
end
