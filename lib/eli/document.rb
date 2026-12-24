module Eli
  class Document
    attr_reader :label

    FENCE = /\A\s*(```|~~~)/
    HEADING = /\A#+\s+(.*?)\s*\z/
    BULLET = /\A(\s*)([-*+])\s+(.*?)\s*\z/

    def initialize(text, label)
      @rows = text.gsub("\r\n", "\n").tr("\r", "\n").lines
      @label = label
    end

    def size
      @rows.size
    end

    def regions
      @regions ||= scan
    end

    private

    def scan
      regions = []
      visible.each_with_index.inject(nil) do |open, (row, index)|
        take(regions, open, row, index + 1)
      end
      regions
    end

    def take(regions, open, row, number)
      return start(regions, row) if HEADING.match?(row)
      return add(regions, row, number) if BULLET.match?(row)

      continue(open, row.strip)
    end

    def start(regions, row)
      regions << Region.new(HEADING.match(row)[1])
      nil
    end

    def add(regions, row, number)
      indent, mark, text = BULLET.match(row).captures
      bullet = Bullet.new(number, mark, indent.size, text)
      current(regions).bullets << bullet
      bullet
    end

    def current(regions)
      regions << Region.new(nil) if regions.empty?
      regions.last
    end

    def continue(open, text)
      return nil if text.empty?

      open&.add(text)
      open
    end

    def visible
      fence = nil
      @rows.each_with_index.map do |row, index|
        before, fence = fence, toggle(fence, row)
        before || fence || index < front ? "\n" : row
      end
    end

    def toggle(fence, row)
      mark = row[FENCE, 1]
      return mark if fence.nil?

      fence == mark ? nil : fence
    end

    def front
      @front ||= begin
        rest = @rows.drop(1).index { |row| row.chomp == '---' }
        @rows.first&.chomp == '---' && rest ? rest + 2 : 0
      end
    end
  end
end
