require_relative 'link_scan'
require_relative 'region_scan'
require_relative 'visible'
module Eli
  module Claude
    module Md
      class Document
        attr_reader :folder

        def initialize(text, folder = nil)
          @rows = text.gsub("\r\n", "\n").tr("\r", "\n").lines
          @folder = folder
        end

        def size
          @rows.size
        end

        def lines
          @rows.map(&:chomp)
        end

        def regions
          @regions ||= RegionScan.new(visible).regions
        end

        def links
          LinkScan.new(visible).links
        end

        def visible
          Visible.new(@rows).rows
        end
      end
    end
  end
end
