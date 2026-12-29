require_relative '../../ports/disk'
require_relative '../../ports/utf8'
require_relative '../../schema/checks'
require_relative '../../output/fault'
require_relative '../../output/hit'

module Eli
  module Kinds
    module Claude
      class Lint
        include Ports
        include Schema
        include Output
        Document = Md::Document
        Links = Schema::Checks::Links

        def initialize(file, template, disk = Disk)
          @file = file
          @template = template
          @disk = disk
        end

        def hits
          return [] unless @disk.readable?(@file)

          sorted(faults).map { |fault| Hit.new(@file, fault) }
        end

        private

        def scan
          @scan ||= Scan.new(text, File.dirname(@file))
        end

        def text
          @text ||= Utf8.read(@file, @disk)
        end

        def sorted(faults)
          faults.sort_by.with_index { |fault, i| [fault.line, i] }
        end

        def faults
          bullets + links + size
        end

        def links
          Links.new(scan, nil, 'does not exist', @disk).faults
        end

        def bullets
          scan.items.reject { |item| item.mark == want }.map do |item|
            Fault.new(item.line, nil, "bullet #{item.mark} must be #{want}")
          end
        end

        def want
          @template.value('bullets', 'mark')
        end

        def size
          limit = @template.value('size')
          count = Document.new(text).size
          return [] unless count > limit

          [Fault.new(limit + 1, nil, "size #{count} > #{limit}")]
        end
      end
    end
  end
end
