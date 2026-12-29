require_relative 'ports/disk'
require_relative 'ports/utf8'
require_relative 'schema/checks'
require_relative 'schema/template'
require_relative 'output/error'

module Eli
  class Lint
    include Ports
    include Schema
    Document = Md::Document
    Config = Settings::Config
    Error = Output::Error

    def initialize(name, home, cwd)
      @name = name
      @home = Utf8.of(home)
      @cwd = cwd
      @template = Template.new(name, Checks, section, label)
    end

    def lines
      raise Error, "no #{@template.file}" unless Disk.file?(path)
      raise Error, "#{@template.file} cannot be read" unless readable?

      document = Document.new(source, File.dirname(path))
      sorted(faults(document)).map { |fault| text(fault) }
    end

    private

    def source
      Utf8.read(path)
    rescue Wide
      raise Error, "#{@template.file} is not UTF-8"
    end

    def faults(document)
      @template.checks.flat_map { |key, value| check(document, key, value) }
    end

    def sorted(faults)
      faults.sort_by.with_index { |fault, index| [fault.line, index] }
    end

    def text(fault)
      place = "#{@template.file}:#{fault.line}"
      "#{place} #{[fault.region, fault.text].compact.join(' ')}"
    end

    def section
      config.section(@name)
    end

    def label
      config.label
    end

    def config
      dir = File.dirname(expand(Template.new(@name).file))
      Config.new(dir, @home, @cwd)
    end

    def path
      expand(@template.file)
    end

    def readable?
      Disk.readable?(path)
    end

    def expand(file)
      file.sub(/\A~/, @home)
    end

    def check(document, key, value)
      kind = checker(key)
      return kind.new(document, value).faults if kind.whole?

      document.regions.flat_map do |region|
        kind.new(region, @template.limit(region.name, key, value)).faults
      end
    end

    def checker(key)
      Checks.check(key)
    end
  end
end
