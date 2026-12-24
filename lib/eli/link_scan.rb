module Eli
  class LinkScan
    LINK = /(?<!!)\[[^\]]*\]\(([^)\s]*)|\A\s{0,3}\[(?!\^)[^\]]+\]:\s*(\S+)/
    CODE = /(?<!`)(`+)(?!`)(.*?)(?<!`)\1(?!`)/

    def initialize(rows)
      @rows = rows
    end

    def links
      name = nil
      @rows.each_with_index.flat_map do |row, index|
        name = heading(row) || name
        targets(row).map { |target| Link.new(index + 1, name, target) }
      end
    end

    private

    def heading(row)
      Document::HEADING.match(row)&.[](1)
    end

    def targets(row)
      row.gsub(CODE, '').scan(LINK).flatten.compact
    end
  end
end
