module Eli
  class Lint
    def initialize(name, home = Dir.home)
      @template = Template.new(name)
      @home = home
    end

    def lines
      raise Error, "no #{@template.file}" unless File.file?(path)

      document = Document.new(File.read(path), @template.file)
      @template.checks.flat_map { |key, value| check(document, key, value) }
    end

    private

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
