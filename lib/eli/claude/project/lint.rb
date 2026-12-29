require_relative '../md/document'
require_relative '../../config/disk'
require_relative '../../config/utf8'
require_relative '../md/limits/links'
require_relative '../../output/finding'
require_relative 'scan'

module Eli
  module Claude
    module Project
      class Lint
        include Config
        Document = Eli::Claude::Md::Document
        Links = Eli::Claude::Md::Limits::Links
        Finding = Output::Finding

        def initialize(file, template, disk = Disk)
          @file = file
          @template = template
          @disk = disk
        end

        def findings
          return [] unless @disk.readable?(@file)

          sorted(found).map { |finding| finding.at(@file) }
        end

        private

        def scan
          @scan ||= Scan.new(text, File.dirname(@file))
        end

        def text
          @text ||= Utf8.read(@file, @disk)
        end

        def sorted(list)
          list.sort_by.with_index { |finding, i| [finding.line, i] }
        end

        def found
          bullets + links + size
        end

        def links
          Links.new(scan, nil, 'does not exist', @disk).findings
        end

        def bullets
          scan.items.reject { |item| item.mark == want }.map do |item|
            Finding.new(item.line, nil, "bullet #{item.mark} must be #{want}")
          end
        end

        def want
          @template.value('bullets', 'mark')
        end

        def size
          limit = @template.value('size')
          count = Document.new(text).size
          return [] unless count > limit

          [Finding.new(limit + 1, nil, "size #{count} > #{limit}")]
        end
      end
    end
  end
end
