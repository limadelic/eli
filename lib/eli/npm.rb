module Eli
  class Npm
    def initialize(argv, path = ENV.fetch('PATH'))
      @argv = argv
      @path = path
    end

    def run
      exec([found, 'eli'], *@argv)
    end

    private

    def found
      files = @path.split(File::PATH_SEPARATOR).map { |dir| File.join(dir, 'eli') }
      files.find { |file| js?(file) } || raise(Error, 'no npm eli on the PATH')
    end

    def js?(file)
      File.file?(file) && File.executable?(file) &&
        File.realpath(file).end_with?('.js')
    end
  end
end
