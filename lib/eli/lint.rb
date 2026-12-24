module Eli
  class Lint
    def initialize(name, home = Dir.home)
      @template = Template.new(name)
      @home = home
    end

    def lines
      raise Error, "no #{@template.file}" unless File.file?(path)

      sorted(faults(Document.new(File.read(path), @template.file)))
    end

    private

    def faults(document)
      @template.checks.flat_map { |key, value| check(document, key, value) }
    end

    def sorted(faults)
      faults.sort_by.with_index { |fault, index| [line(fault), index] }
    end

    def line(fault)
      fault[/:(\d+) /, 1].to_i
    end

    def path
      @template.file.sub(/\A~/, @home)
    end

    def check(document, key, value)
      name = key.to_s.capitalize
      raise Error, "no check #{key}" unless Checks.const_defined?(name, false)

      Checks.const_get(name).new(document, value).faults
    end
  end
end
