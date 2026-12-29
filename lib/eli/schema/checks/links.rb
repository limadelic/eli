require 'uri'
require_relative '../../ports/disk'
require_relative '../../ports/utf8'
require_relative '../../output/fault'

module Eli
  module Schema
    module Checks
      class Links
        Fault = Output::Fault
        include Ports
        SKIP = %r{\A\z|\A[a-z][a-z0-9+.-]*:|\A[/~]}i

        def self.whole?
          true
        end

        def self.keys(_value)
          'exist'
        end

        def initialize(document, _rule, miss = 'is not there', disk = Disk)
          @document = document
          @miss = miss
          @disk = disk
        end

        def faults
          @document.links.filter_map do |link|
            file = bare(link.target)
            fault(link, file) if checked?(file) && !exist?(file)
          end
        end

        private

        def bare(target)
          target.sub(/[#?].*\z/, '')
        end

        def checked?(file)
          !SKIP.match?(file)
        end

        def exist?(file)
          path = Utf8.unescape(file)
          @disk.exist?(Disk.join(@document.folder, path))
        end

        def fault(link, file)
          Fault.new(link.line, link.region, "link #{file} #{@miss}")
        end
      end
    end
  end
end
