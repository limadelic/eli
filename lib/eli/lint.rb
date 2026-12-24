module Eli
  class Lint
    WHOLE = %w[lines regions]

    def initialize(name, home = Dir.home)
      @template = Template.new(name)
      @home = home
    end

    def lines
      raise Error, "no #{@template.file}" unless File.file?(path)

      document = Document.new(File.read(path).scrub)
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

    def path
      @template.file.sub(/\A~/, @home)
    end

    def check(document, key, value)
      kind = checker(key)
      return kind.new(document, value).faults if WHOLE.include?(key)

      document.regions.flat_map do |region|
        region_check(kind, region, key, value)
      end
    end

    def region_check(kind, region, key, value)
      rules = @template.limit(region.name, key, value)
      kind.new(Scope.new(region), rules).faults
    end

    def checker(key)
      name = key.to_s.capitalize
      raise Error, "no check #{key}" unless Checks.const_defined?(name, false)

      Checks.const_get(name)
    end
  end
end
