module Eli
  class CLI
    TABLE = { 'rules' => :rules, 'pr' => :pr }

    def initialize(argv)
      @argv = argv
    end

    def run
      ruby? ? send(TABLE[@argv[0]]) : Npm.new(@argv).run
    rescue Error => e
      warn e.message
      2
    end

    private

    def ruby?
      return Rules::LISTS.key?(@argv[1]) if @argv[0] == 'rules'

      TABLE.key?(@argv[0])
    end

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
