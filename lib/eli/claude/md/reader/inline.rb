require 'cgi/escape'
require 'strscan'

module Eli
  module Claude
    module Md
      module Reader
        class Inline
          PATTERN = Targets::PATTERN
          ESCAPE = /\\([!-\/:-@\x5b-\x60{-~])/
          BREAK = /\\\n/
          TICKS = /`+/
          HTML = %r{<!--.*?-->|</?[A-Za-z][A-Za-z0-9-]*(?:\s[^<>]*)?/?>}m
          AUTO = /<([A-Za-z][A-Za-z0-9+.-]{1,31}:[^<>\s]*|[^<>\s@]+@[^<>\s]+)>/
          IMAGE = %r{!\[[^\]]*\]\([^)]*\)}
          TITLE = /(?:\s+(?:"[^"]*"|'[^']*'|\([^()]*\)))?/
          TARGET = %r{\(\s*(?:<[^<>\n]*>|[^\s()]*)#{TITLE}\s*\)}
          LINK = %r{\[((?:[^\[\]]|\[[^\[\]]*\])*)\]#{TARGET}}
          DELIM = /\*+|_+/
          PLAIN = /[^\\&`<!\[*_]+/
          NUMBER = '#[0-9]{1,7}|#[xX][0-9a-fA-F]{1,6}'
          ENTITY = /&(?:#{NUMBER}|[A-Za-z][A-Za-z0-9]*);/
          RULES = %i[
            escaped entity hard ticks autolink html image link emphasis
          ].freeze
          WRAPS = %i[wrap link].freeze

          def self.plain(text)
            new(text).tokens.map { |kind, value| spell(kind, value) }.join
          end

          def self.words(text)
            new(text).tokens.map { |kind, value| top(kind, value) }.join
          end

          def self.targets(text) = Targets.of(new(text, 0, PATTERN).tokens)

          def self.spell(kind, value = nil, *)
            return value.map { spell(*_1) }.join if WRAPS.include?(kind)

            { break: ' ', image: '' }.fetch(kind, value)
          end

          def self.top(kind, value)
            %i[wrap link image].include?(kind) ? '' : spell(kind, value)
          end

          def initialize(text, at = 0, pattern = LINK)
            @text = text
            @at = at
            @pattern = pattern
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
            return [:text, @scan.scan(PLAIN)] if @scan.match?(PLAIN)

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
            start = @scan.charpos if @scan.match?(@pattern)
            return unless start && @scan.scan(@pattern)

            [:link, nested(@scan[1], start + 1).tokens, @scan[2], @at + start]
          end

          def nested(text, from)
            Inline.new(text, @at + from, @pattern)
          end

          def emphasis
            mark = @scan.scan(DELIM)
            return unless mark

            from = @scan.charpos
            body = opens?(mark) && @closer.find(mark)
            body ? [:wrap, nested(body, from).tokens] : [:text, mark]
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
  end
end
