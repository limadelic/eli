module Eli
  class Lint
    def initialize(name, home = Dir.home)
      @name = name
      @home = Utf8.of(home)
      @template = Template.new(name, Checks, section)
    end

    def lines
      raise Error, "no #{@template.file}" unless File.file?(path)
      raise Error, "#{@template.file} cannot be read" unless readable?

      document = Md::Document.new(Utf8.read(path), File.dirname(path))
      sorted(faults(document)).map { |fault| text(fault) }
    end

    private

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
      Settings::Config
        .new(File.dirname(expand(Template.new(@name).file)))
        .section(@name)
    end

    def path
      expand(@template.file)
    end

    def readable?
      File.readable?(path)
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
      Checks.const_get(key.to_s.capitalize)
    end
  end
end
