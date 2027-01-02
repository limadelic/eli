require 'uri'
require_relative '../../../config/disk'
require_relative '../../../config/utf8'
require_relative '../../../output/finding'

module Eli
  module Claude
    module Md
      module Limits
        class Links
          Finding = Output::Finding
          include Config
          SKIP = %r{\A\z|\A[a-z][a-z0-9+.-]*:|\A[/~]}i
          ROOTS = {
            '${CLAUDE_SKILL_DIR}' => 'SKILL.md',
            '${CLAUDE_PLUGIN_ROOT}' => '.claude-plugin'
          }.freeze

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

          def findings
            @document.links.filter_map do |link|
              file = bare(link.target)
              finding(link, file) if checked?(file) && !exist?(file)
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
            @disk.exist?(Disk.join(*place(path)))
          end

          def place(path)
            name, mark = ROOTS.find { |key, _| path.start_with?(key) }
            root = mark && base(mark)
            return [root, path.delete_prefix(name)] if root

            [@document.folder, path]
          end

          def base(mark)
            Disk.ascend(@document.folder).find do |dir|
              @disk.exist?(Disk.join(dir, mark))
            end
          end

          def finding(link, file)
            Finding.new(link.line, link.region, "link #{file} #{@miss}")
          end
        end
      end
    end
  end
end
