module Eli
  class Global
    FILE = '.claude/CLAUDE.md'
    LABEL = "~/#{FILE}"

    def self.check(home = Dir.home)
      path = File.join(home, FILE)
      raise Error, "no #{LABEL}" unless File.file?(path)

      Size.new(File.read(path), LABEL).lines
    end
  end
end
