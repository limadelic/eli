require_relative '../md/document'
require_relative 'lists'
require_relative '../../config/disk'
require_relative '../../config/utf8'
require_relative 'rules'
require_relative '../../config/template'
require_relative '../../output/error'
require_relative '../../config/layers/values'

module Eli
  module Claude
    module Global
      class Lint
        include Config
        Document = Md::Document
        Error = Output::Error
        Values = Config::Layers::Values
        PATH = File.expand_path('global.yml', __dir__)
        attr_reader :template

        def initialize(home, cwd)
          raise Error, Disk.gone unless cwd

          @name = File.basename(PATH, '.yml')
          @home = Utf8.of(home)
          @cwd = cwd
          @template = Template.new(PATH, Rules, section, label)
        end

        def lines
          raise Error, absent unless here?
          raise Error, Disk.unread(@template.file, path) unless readable?

          document = Document.new(source, File.dirname(path))
          sorted(findings(document)).map { |finding| text(finding) }
        end

        def spec
          @template.text
        end

        def file
          @template.file
        end

        def blank?
          readable? && Disk.bytes(path).empty?
        end

        def unknown
          config.unknown
        end

        private

        def absent
          words = "no global yet, write your rules in #{@template.file}"
          Disk.absent(@template.file, path, words)
        end

        def here?
          Disk.present?(path)
        end

        def source
          Disk.read(path)
        rescue Utf16
          raise Error, "#{@template.file} #{Disk.wide}"
        end

        def findings(document)
          @template.checks.flat_map { |key, value| check(document, key, value) }
            .concat(Lists.new(document.lines, @template).findings)
        end

        def sorted(findings)
          findings.sort_by.with_index { |finding, index| [finding.line, index] }
        end

        def text(finding)
          place = "#{@template.file}:#{finding.line}"
          "#{place} #{[finding.region, finding.text].compact.join(' ')}"
        end

        def section
          config.section(@name)
        end

        def label
          config.label
        end

        def config
          dir = File.dirname(expand(Template.new(PATH, Rules).file))
          Values.new(dir, @home, @cwd)
        end

        def path
          expand(@template.file)
        end

        def readable?
          Disk.file?(path) && Disk.readable?(path)
        end

        def expand(file)
          file.sub(/\A~/, @home)
        end

        def check(document, key, value)
          kind = checker(key)
          return kind.new(document, value).findings if kind.whole?

          document.regions.flat_map do |region|
            kind.new(region, @template.limit(region.name, key, value)).findings
          end
        end

        def checker(key)
          Rules.check(key)
        end
      end
    end
  end
end
