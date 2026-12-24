module Eli
  class CLI
    TABLE = { 'rules' => :rules, 'pr' => :pr }.freeze

    def initialize(argv)
      @argv = argv
    end

    def run
      send(TABLE.fetch(@argv[0]))
    end

    private

    def rules
      puts Rules.lines(@argv[1])
      0
    end

    def pr
      lines = Pr.check(Dir.pwd)
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end
  end
end
